/**
 * @file RegexEngine.hpp
 * @author Paul Baxter
 * @brief Lexical analyzer generator using Thompson NFA, Powerset DFA conversion, 
 *        Hopcroft minimization, and dynamic C++ tokenizer code generation.
 */

#pragma once

#include <iostream>
#include <vector>
#include <string>
#include <string_view>
#include <memory>
#include <set>
#include <map>
#include <tuple>
#include <stdexcept>
#include <cctype>
#include <algorithm>
#include <sstream>
#include <format>
#include <initializer_list>

// ==============================================================
// 1. DATA STRUCTURES & NFA BUILDER
// ==============================================================

/**
 * @struct CharRange
 * @brief Represents an inclusive byte range \c [low, high] for character matching transitions.
 */
struct CharRange {
    unsigned char low;  /**< Lower bound byte value (inclusive). */
    unsigned char high; /**< Upper bound byte value (inclusive). */
};

/**
 * @struct NFAState
 * @brief Represents a state node within a Non-deterministic Finite Automaton (NFA).
 */
struct NFAState {
    int id;                     /**< Unique identifier for the NFA state. */
    bool is_accept = false;     /**< Flag indicating if this is an accepting/final state. */
    int token_id = 0;           /**< Associated token identifier returned upon matching. */
    bool anchor_bol = false;    /**< Requires match at the beginning of a line / column 1 (^). */
    bool anchor_eol = false;    /**< Requires match at the end of a line / EOF ($). */

    std::vector<NFAState*> epsilon_transitions; /**< Unconditional (\f$\epsilon\f$) transitions. */

    /**
     * @struct Transition
     * @brief Edge transition conditioned on matching specific character ranges.
     */
    struct Transition {
        std::vector<CharRange> ranges; /**< Accepted character byte ranges. */
        NFAState* target;              /**< Target NFA destination state. */
    };
    std::vector<Transition> transitions; /**< Outgoing character transitions. */
};

/**
 * @struct NFAFragment
 * @brief Sub-graph wrapper representing an NFA fragment with single entry and exit points.
 */
struct NFAFragment {
    NFAState* start = nullptr; /**< Entry state of the NFA fragment. */
    NFAState* end = nullptr;   /**< Exit state of the NFA fragment. */
};

/**
 * @class NFABuilder
 * @brief Parses regular expressions and constructs non-deterministic finite automata using Thompson's algorithm.
 */
class NFABuilder {
private:
    std::vector<std::unique_ptr<NFAState>> all_states_; /**< Memory owner for created NFA states. */
    int next_id_ = 0;                                   /**< Counter for generating unique state IDs. */
    bool case_insensitive_ = false;                     /**< Flag toggling case-folding behavior. */

    /**
     * @brief Parses and resolves escape sequences within regex character classes or expressions.
     * @param pattern Reference to the regex source pattern string.
     * @param pos In/Out cursor index within the pattern.
     * @return Decoded character byte.
     * @throws std::runtime_error If hex or octal escape sequences are malformed/out-of-bounds.
     */
    char parseClassChar(const std::string& pattern, size_t& pos) {
        if (pos >= pattern.length()) {
            return '\0';
        }

        char c = pattern[pos++];
        const size_t len = pattern.length();

        if (c == '\\' && pos < len) {
            char escaped = pattern[pos++];

            switch (escaped) {
                case 'n': return '\n';
                case 'r': return '\r';
                case 't': return '\t';
                case 'f': return '\f';
                case 'v': return '\v';
                case 'a': return '\a';

                case 'x': {
                    if (pos < len && std::isxdigit(static_cast<unsigned char>(pattern[pos]))) {
                        auto hexDigit = [](char ch) -> int {
                            if (ch >= '0' && ch <= '9') return ch - '0';
                            if (ch >= 'a' && ch <= 'f') return ch - 'a' + 10;
                            if (ch >= 'A' && ch <= 'F') return ch - 'A' + 10;
                            return 0;
                        };

                        int val = hexDigit(pattern[pos++]);
                        if (pos < len && std::isxdigit(static_cast<unsigned char>(pattern[pos]))) {
                            val = (val << 4) | hexDigit(pattern[pos++]);
                        }
                        return static_cast<char>(val);
                    }
                    throw std::runtime_error("Invalid hex escape sequence");
                }

                default: {
                    if (escaped >= '0' && escaped <= '7') {
                        int val = escaped - '0';
                        int digits = 1;
                        while (digits < 3 && pos < len && pattern[pos] >= '0' && pattern[pos] <= '7') {
                            val = (val << 3) | (pattern[pos++] - '0');
                            digits++;
                        }
                        if (val > 255) {
                            throw std::runtime_error("Octal escape sequence out of range (> 255)");
                        }
                        return static_cast<char>(val);
                    }
                    return escaped;
                }
            }
        }
        return c;
    }

    /**
     * @brief Applies case-folding expansion across a list of byte ranges.
     * @param input_ranges Vector of base character ranges.
     * @return Transformed vector of ranges containing both upper and lower case variants.
     */
    std::vector<CharRange> applyCaseInsensitivity(const std::vector<CharRange>& input_ranges) {
        if (!case_insensitive_) return input_ranges;
        std::set<unsigned char> bytes;
        for (const auto& r : input_ranges) {
            for (int ch = r.low; ch <= r.high; ++ch) {
                unsigned char b = static_cast<unsigned char>(ch);
                bytes.insert(b);
                if (std::isalpha(b)) {
                    bytes.insert(static_cast<unsigned char>(std::tolower(b)));
                    bytes.insert(static_cast<unsigned char>(std::toupper(b)));
                }
            }
        }
        std::vector<CharRange> result;
        if (bytes.empty()) return result;
        auto it = bytes.begin();
        unsigned char range_start = *it, prev = *it;
        it++;
        for (; it != bytes.end(); ++it) {
            if (*it == prev + 1) prev = *it;
            else {
                result.push_back({ range_start, prev });
                range_start = *it;
                prev = *it;
            }
        }
        result.push_back({ range_start, prev });
        return result;
    }

public:
    /**
     * @brief Allocates and initializes a new NFA state managed by this builder.
     * @return Pointer to the newly created NFAState object.
     */
    NFAState* createState() {
        auto state = std::make_unique<NFAState>();
        state->id = next_id_++;
        NFAState* ptr = state.get();
        all_states_.push_back(std::move(state));
        return ptr;
    }

    /**
     * @brief Constructs a primitive NFA fragment matching specified character ranges.
     * @param ranges Set of valid byte range transitions.
     * @param apply_case If true, expands character ranges for case insensitivity.
     * @return NFAFragment matching the range.
     */
    NFAFragment makeRange(const std::vector<CharRange>& ranges, bool apply_case = true) {
        NFAState* start = createState();
        NFAState* end = createState();
        std::vector<CharRange> final_ranges = apply_case ? applyCaseInsensitivity(ranges) : ranges;
        start->transitions.push_back({ final_ranges, end });
        return { start, end };
    }

    /**
     * @brief Concatenates two NFA fragments sequentially (\c AB ).
     * @param first The prefix NFA fragment.
     * @param second The suffix NFA fragment.
     * @return Combined NFA fragment.
     */
    NFAFragment makeConcat(const NFAFragment& first, const NFAFragment& second) {
        first.end->epsilon_transitions.push_back(second.start);
        return { first.start, second.end };
    }

    /**
     * @brief Constructs an alternation NFA fragment (\c A|B ).
     * @param first Left choice NFA fragment.
     * @param second Right choice NFA fragment.
     * @return Combined NFA fragment matching either branch.
     */
    NFAFragment makeOr(const NFAFragment& first, const NFAFragment& second) {
        NFAState* start = createState();
        NFAState* end = createState();
        start->epsilon_transitions.push_back(first.start);
        start->epsilon_transitions.push_back(second.start);
        first.end->epsilon_transitions.push_back(end);
        second.end->epsilon_transitions.push_back(end);
        return { start, end };
    }

    /**
     * @brief Constructs a Kleene star repetition fragment (\c A* ).
     * @param frag Base NFA fragment to repeat 0 or more times.
     * @return Fragment representing zero-or-more repetition.
     */
    NFAFragment makeStar(const NFAFragment& frag) {
        NFAState* start = createState();
        NFAState* end = createState();
        start->epsilon_transitions.push_back(frag.start);
        start->epsilon_transitions.push_back(end);
        frag.end->epsilon_transitions.push_back(frag.start);
        frag.end->epsilon_transitions.push_back(end);
        return { start, end };
    }

    /**
     * @brief Constructs a Kleene plus repetition fragment (\c A+ ).
     * @param frag Base NFA fragment to repeat 1 or more times.
     * @return Fragment representing one-or-more repetition.
     */
    NFAFragment makePlus(const NFAFragment& frag) {
        NFAState* start = createState();
        NFAState* end = createState();
        start->epsilon_transitions.push_back(frag.start);
        frag.end->epsilon_transitions.push_back(frag.start);
        frag.end->epsilon_transitions.push_back(end);
        return { start, end };
    }

    /**
     * @brief Constructs an optional fragment (\c A? ).
     * @param frag Base NFA fragment to match zero or one time.
     * @return Fragment representing zero-or-one occurrence.
     */
    NFAFragment makeOptional(const NFAFragment& frag) {
        NFAState* start = createState();
        NFAState* end = createState();
        start->epsilon_transitions.push_back(frag.start);
        start->epsilon_transitions.push_back(end);
        frag.end->epsilon_transitions.push_back(end);
        return { start, end };
    }

    /**
     * @brief Compiles a full regular expression string into an NFA fragment graph.
     * @param pattern The regular expression source pattern.
     * @param case_insensitive Enables case-insensitive matching across the expression.
     * @return Entire constructed NFAFragment.
     * @throws std::runtime_error On syntax error or trailing unexpected input.
     */
    NFAFragment buildFromRegex(const std::string& pattern, bool case_insensitive = false) {
        case_insensitive_ = case_insensitive;
        size_t pos = 0;
        NFAFragment frag = parseExpression(pattern, pos);
        if (pos < pattern.size()) throw std::runtime_error("Unexpected trailing char");
        return frag;
    }

private:
    /**
     * @brief Parses top-level regex alternation expressions (\c term1|term2|... ).
     */
    NFAFragment parseExpression(const std::string& pat, size_t& pos) {
        NFAFragment left = parseConcat(pat, pos);
        while (pos < pat.size() && pat[pos] == '|') {
            pos++;
            left = makeOr(left, parseConcat(pat, pos));
        }
        return left;
    }

    /**
     * @brief Parses concatenation of adjacent regex atomic terms (\c atom1atom2... ).
     */
    NFAFragment parseConcat(const std::string& pat, size_t& pos) {
        std::vector<NFAFragment> terms;
        while (pos < pat.size() && pat[pos] != '|' && pat[pos] != ')') {
            terms.push_back(parseQuantifiedAtom(pat, pos));
        }
        if (terms.empty()) {
            NFAState* s = createState();
            NFAState* e = createState();
            s->epsilon_transitions.push_back(e);
            return { s, e };
        }
        NFAFragment res = terms[0];
        for (size_t i = 1; i < terms.size(); ++i) res = makeConcat(res, terms[i]);
        return res;
    }

    /**
     * @brief Parses quantified regex atoms (\c atom* , \c atom+ , \c atom? , \c atom{m,n} ).
     */
    NFAFragment parseQuantifiedAtom(const std::string& pat, size_t& pos) {
        size_t atom_start = pos;
        NFAFragment frag = parseAtom(pat, pos);
        if (pos >= pat.size()) return frag;
        char c = pat[pos];
        if (c == '*') {
            pos++;
            return makeStar(frag);
        }
        if (c == '+') {
            pos++;
            return makePlus(frag);
        }
        if (c == '?') {
            pos++;
            return makeOptional(frag);
        }
        if (c == '{') {
            pos++;
            size_t close = pat.find('}', pos);
            if (close == std::string::npos) throw std::runtime_error("Unmatched '{'");
            std::string r_str = pat.substr(pos, close - pos);
            pos = close + 1;
            int min_rep = 0, max_rep = 0;
            size_t comma = r_str.find(',');
            if (comma == std::string::npos) min_rep = max_rep = std::stoi(r_str);
            else {
                min_rep = std::stoi(r_str.substr(0, comma));
                std::string max_s = r_str.substr(comma + 1);
                max_rep = max_s.empty() ? -1 : std::stoi(max_s);
            }
            std::vector<NFAFragment> chain;
            for (int i = 0; i < min_rep; ++i) {
                size_t p = atom_start;
                chain.push_back(parseAtom(pat, p));
            }
            if (max_rep == -1) {
                size_t p = atom_start;
                chain.push_back(makeStar(parseAtom(pat, p)));
            }
            else {
                for (int i = min_rep; i < max_rep; ++i) {
                    size_t p = atom_start;
                    chain.push_back(makeOptional(parseAtom(pat, p)));
                }
            }
            if (chain.empty()) {
                NFAState* s = createState();
                NFAState* e = createState();
                s->epsilon_transitions.push_back(e);
                return { s, e };
            }
            NFAFragment res = chain[0];
            for (size_t i = 1; i < chain.size(); ++i) res = makeConcat(res, chain[i]);
            return res;
        }
        return frag;
    }

    /**
     * @brief Parses primary regex units (character literals, character classes, shorthand macros, grouping).
     */
    NFAFragment parseAtom(const std::string& pat, size_t& pos) {
        char c = pat[pos];
        if (c == '(') {
            pos++;
            NFAFragment inner = parseExpression(pat, pos);
            pos++; // consume ')'
            return inner;
        }
        if (c == '[') return parseCharacterClass(pat, pos);

        if (c == '.') {
            pos++;
            return makeRange({
                {0, static_cast<unsigned char>('\n' - 1)},
                {static_cast<unsigned char>('\n' + 1), 255}
            }, false);
        }

        if (c == '^') {
            pos++;
            return makeRange({ {'^', '^'} });
        }
        if (c == '$') {
            pos++;
            return makeRange({ {'$', '$'} });
        }

        if (c == '\\') {
            pos++;
            char e = pat[pos++];
            if (e == 'd') return makeRange({ {'0', '9'} });
            if (e == 'w') return makeRange({ {'a', 'z'}, {'A', 'Z'}, {'0', '9'}, {'_', '_'} });
            if (e == 's') return makeRange({ {' ', ' '}, {'\t', '\r'} });
            if (e == 'D') return makeRange({ 
                {0, static_cast<unsigned char>('0'-1)},
                {static_cast<unsigned char>('9'+1), static_cast<unsigned char>(255)}
            });
            if (e == 'W') return makeRange({
                {0, static_cast<unsigned char>('0'-1)},
                {static_cast<unsigned char>('9'+1), static_cast<unsigned char>('A'-1)},
                {static_cast<unsigned char>('Z'+1), static_cast<unsigned char>('_'-1)},
                {static_cast<unsigned char>('_'+1), static_cast<unsigned char>('a'-1)},
                {static_cast<unsigned char>('z'+1), static_cast<unsigned char>(255)}
            });
            if (e == 'S') return makeRange({ 
                {0, static_cast<unsigned char>('\t'-1)},
                {static_cast<unsigned char>('\r'+1), static_cast<unsigned char>(' '-1)},
                {static_cast<unsigned char>(' '+1), static_cast<unsigned char>(255)}
            });

            pos--;
            char r = parseClassChar(pat, pos);
            return makeRange({ {static_cast<unsigned char>(r), static_cast<unsigned char>(r)} });
        }
        pos++;
        return makeRange({ {static_cast<unsigned char>(c), static_cast<unsigned char>(c)} });
    }

    /**
     * @brief Parses explicit bracketed character classes (\c [a-z0-9_] or \c [^A-Z] ).
     */
    NFAFragment parseCharacterClass(const std::string& pat, size_t& pos) {
        pos++;
        bool negated = false;
        if (pos < pat.size() && pat[pos] == '^') {
            negated = true;
            pos++;
        }
        
        std::set<unsigned char> inc;
        
        while (pos < pat.size() && pat[pos] != ']') {
            unsigned char s_c = parseClassChar(pat, pos);
            
            if (pos + 1 < pat.size() && pat[pos] == '-' && pat[pos + 1] != ']') {
                pos++; // consume '-'
                unsigned char e_c = parseClassChar(pat, pos);
                
                for (int ch = s_c; ch <= e_c; ++ch) {
                    inc.insert(static_cast<unsigned char>(ch));
                }
            } else {
                inc.insert(s_c);
            }
        }
        pos++; // consume ']'

        if (case_insensitive_) {
            std::set<unsigned char> exp;
            for (unsigned char ch : inc) {
                exp.insert(ch);
                if (std::isalpha(ch)) {
                    exp.insert(std::tolower(ch));
                    exp.insert(std::toupper(ch));
                }
            }
            inc = std::move(exp);
        }
        
        if (negated) {
            std::set<unsigned char> inv;
            for (int ch = 0; ch < 256; ++ch) {
                if (inc.find(ch) == inc.end()) inv.insert(ch);
            }
            inc = std::move(inv);
        }

        std::vector<CharRange> ranges;
        if (!inc.empty()) {
            auto it = inc.begin();
            unsigned char rs = static_cast<unsigned char>(*it);
            unsigned char prev = static_cast<unsigned char>(*it);
            it++;

            for (; it != inc.end(); ++it) {
                unsigned char curr = static_cast<unsigned char>(*it);
                if (curr == prev + 1) {
                    prev = curr;
                } else {
                    ranges.push_back({ rs, prev });
                    rs = curr;
                    prev = curr;
                }
            }
            ranges.push_back({ rs, prev });
        }

        return makeRange(ranges, false);
    }
};

// ==============================================================
// 2. DFA CONVERSION
// ==============================================================

/**
 * @struct DFAState
 * @brief Represents a single state in a Deterministic Finite Automaton (DFA).
 */
struct DFAState {
    int id;               /**< DFA state ID index (0 represents dead state). */
    bool is_accept = false;/**< Accepting state flag. */
    int token_id = 0;     /**< Winning rule token identifier upon acceptance. */
    bool anchor_bol = false; /**< Inherited start-of-line anchor constraint. */
    bool anchor_eol = false; /**< Inherited end-of-line anchor constraint. */
    std::map<unsigned char, int> transitions; /**< Map of input byte values to target DFA state IDs. */
};

/**
 * @class DFAConverter
 * @brief Converts Non-deterministic Finite Automata (NFA) to Deterministic Finite Automata (DFA) using Powerset Construction.
 */
class DFAConverter {
private:
    std::vector<std::unique_ptr<DFAState>> dfa_states_; /**< Memory pool of converted DFA states. */

    /**
     * @brief Computes the epsilon-closure (\f$\epsilon\f$-closure) of a given set of NFA states.
     * @param states Input set of NFA states.
     * @return Complete set of reachable states through zero or more epsilon transitions.
     */
    std::set<NFAState*> epsilonClosure(const std::set<NFAState*>& states) {
        std::set<NFAState*> closure = states;
        std::vector<NFAState*> stack(states.begin(), states.end());
        while (!stack.empty()) {
            NFAState* s = stack.back();
            stack.pop_back();
            for (NFAState* next : s->epsilon_transitions) {
                if (closure.insert(next).second) stack.push_back(next);
            }
        }
        return closure;
    }

public:
    /**
     * @brief Converts an NFA graph into a equivalent deterministic state graph.
     * @param master_start Root start state of the master NFA combining all lexing rules.
     * @return Vector of raw pointers to constructed DFA state objects.
     */
    std::vector<DFAState*> convertNFA(NFAState* master_start) {
        dfa_states_.clear();

        // State 0 reserved as the dead state
        auto dead_state = std::make_unique<DFAState>();
        dead_state->id = 0;
        dfa_states_.push_back(std::move(dead_state));

        std::map<std::set<NFAState*>, int> dfa_map;
        std::vector<std::set<NFAState*>> worklist;

        std::set<NFAState*> start_closure = epsilonClosure({master_start});
        auto root = std::make_unique<DFAState>();
        root->id = 1;
        dfa_map[start_closure] = 1;
        worklist.push_back(start_closure);
        dfa_states_.push_back(std::move(root));

        while (!worklist.empty()) {
            std::set<NFAState*> current_nfa_set = worklist.back();
            worklist.pop_back();
            int current_dfa_id = dfa_map[current_nfa_set];

            for (NFAState* nfa_s : current_nfa_set) {
                if (nfa_s->is_accept) {
                    if (!dfa_states_[current_dfa_id]->is_accept || nfa_s->token_id < dfa_states_[current_dfa_id]->token_id) {
                        dfa_states_[current_dfa_id]->is_accept = true;
                        dfa_states_[current_dfa_id]->token_id = nfa_s->token_id;
                        dfa_states_[current_dfa_id]->anchor_bol = nfa_s->anchor_bol;
                        dfa_states_[current_dfa_id]->anchor_eol = nfa_s->anchor_eol;
                    }
                }
            }

            for (int byte_val = 0; byte_val < 256; ++byte_val) {
                std::set<NFAState*> move_set;
                for (NFAState* nfa_s : current_nfa_set) {
                    for (const auto& transition : nfa_s->transitions) {
                        bool matches = false;
                        for (const auto& range : transition.ranges) {
                            if (byte_val >= range.low && byte_val <= range.high) {
                                matches = true;
                                break;
                            }
                        }
                        if (matches) move_set.insert(transition.target);
                    }
                }

                if (move_set.empty()) continue;

                std::set<NFAState*> target_closure = epsilonClosure(move_set);
                if (dfa_map.find(target_closure) == dfa_map.end()) {
                    int new_id = dfa_states_.size();
                    dfa_map[target_closure] = new_id;
                    auto new_dfa = std::make_unique<DFAState>();
                    new_dfa->id = new_id;
                    dfa_states_.push_back(std::move(new_dfa));
                    worklist.push_back(target_closure);
                }
                dfa_states_[current_dfa_id]->transitions[byte_val] = dfa_map[target_closure];
            }
        }
        std::vector<DFAState*> result;
        for (const auto& s : dfa_states_) result.push_back(s.get());
        return result;
    }
};

// ==============================================================
// 3. EQUIVALENCE CLASSES & HOPCROFT MINIMIZATION
// ==============================================================

/**
 * @struct EquivalenceClassResult
 * @brief Holds character equivalence mapping data for transition table compression.
 */
struct EquivalenceClassResult {
    int byte_to_class[256];                            /**< Lookup mapping input byte values to equivalence class IDs. */
    int num_classes;                                   /**< Total number of distinct input character classes. */
    std::vector<std::vector<int>> compressed_transitions; /**< Transition table indexed by [state][class_id]. */
};

/**
 * @brief Identifies identical column behaviors across all DFA states to compute byte equivalence classes.
 * @param dfa Vector of un-minimized DFA state pointers.
 * @return EquivalenceClassResult structure containing mapped character classes and compressed table.
 */
inline EquivalenceClassResult computeClasses(const std::vector<DFAState*>& dfa) {
    EquivalenceClassResult res;
    std::vector<std::vector<int>> partition(dfa.size(), std::vector<int>(256, 0));

    for (size_t s = 0; s < dfa.size(); ++s) {
        for (const auto& [byte_val, target] : dfa[s]->transitions) {
            partition[s][byte_val] = target;
        }
    }

    std::map<std::vector<int>, int> class_map;
    int next_class_id = 0;

    for (int b = 0; b < 256; ++b) {
        std::vector<int> behavior(dfa.size());
        for (size_t s = 0; s < dfa.size(); ++s) behavior[s] = partition[s][b];
        if (class_map.find(behavior) == class_map.end()) class_map[behavior] = next_class_id++;
        res.byte_to_class[b] = class_map[behavior];
    }
    res.num_classes = next_class_id;
    res.compressed_transitions.assign(dfa.size(), std::vector<int>(res.num_classes, 0));

    for (int b = 0; b < 256; ++b) {
        int cls = res.byte_to_class[b];
        for (size_t s = 0; s < dfa.size(); ++s) res.compressed_transitions[s][cls] = partition[s][b];
    }
    return res;
}

/**
 * @brief Minimizes a DFA graph using Hopcroft's partition-refinement algorithm.
 * @param states Input un-minimized DFA states.
 * @param eq Computed byte equivalence classes for transition lookup.
 * @return Vector of unique pointers owning the minimized DFA states.
 */
inline std::vector<std::unique_ptr<DFAState>> minimizeDFA(const std::vector<DFAState*>& states, const EquivalenceClassResult& eq) {
    if (states.size() <= 2) {
        std::vector<std::unique_ptr<DFAState>> copy;
        for (const auto* s : states) {
            auto n = std::make_unique<DFAState>();
            *n = *s;
            copy.push_back(std::move(n));
        }
        return copy;
    }

    int num_states = states.size();
    std::map<std::tuple<bool, int, bool, bool>, std::set<int>> initial_groups;
    for (int i = 1; i < num_states; ++i) {
        initial_groups[{
            states[i]->is_accept,
            states[i]->token_id,
            states[i]->anchor_bol,
            states[i]->anchor_eol
        }].insert(i);
    }

    std::vector<std::set<int>> partitions = {{0}};
    for (auto& [key, group] : initial_groups) partitions.push_back(group);

    std::vector<int> s_to_p(num_states, 0);
    auto updateMap = [&]() {
        for (size_t p = 0; p < partitions.size(); ++p) {
            for (int s : partitions[p]) s_to_p[s] = p;
        }
    };
    updateMap();

    std::vector<int> worklist;
    for (size_t p = 1; p < partitions.size(); ++p) worklist.push_back(p);

    while (!worklist.empty()) {
        int act_idx = worklist.back();
        worklist.pop_back();
        std::set<int> active_set = partitions[act_idx];

        for (int cls = 0; cls < eq.num_classes; ++cls) {
            std::set<int> preds;
            for (int s = 0; s < num_states; ++s) {
                if (active_set.count(eq.compressed_transitions[s][cls])) preds.insert(s);
            }
            if (preds.empty()) continue;

            size_t num_p = partitions.size();
            for (size_t p = 0; p < num_p; ++p) {
                std::set<int> inters, diff;
                for (int s : partitions[p]) {
                    if (preds.count(s)) inters.insert(s);
                    else diff.insert(s);
                }
                if (!inters.empty() && !diff.empty()) {
                    partitions[p] = inters;
                    partitions.push_back(diff);
                    int new_p = partitions.size() - 1;
                    updateMap();
                    auto wl_it = std::find(worklist.begin(), worklist.end(), p);
                    if (wl_it != worklist.end()) worklist.push_back(new_p);
                    else {
                        if (inters.size() <= diff.size()) worklist.push_back(p);
                        else worklist.push_back(new_p);
                    }
                }
            }
        }
    }

    std::vector<int> p_to_new(partitions.size(), -1);
    p_to_new[0] = 0;
    p_to_new[s_to_p[1]] = 1;
    int next_id = 2;
    for (size_t p = 0; p < partitions.size(); ++p) {
        if (p_to_new[p] == -1) p_to_new[p] = next_id++;
    }

    std::vector<std::unique_ptr<DFAState>> min_dfa(partitions.size());
    for (size_t p = 0; p < partitions.size(); ++p) {
        int n_id = p_to_new[p];
        int old_s = *partitions[p].begin();
        auto n_state = std::make_unique<DFAState>();
        n_state->id = n_id;
        n_state->is_accept = states[old_s]->is_accept;
        n_state->token_id = states[old_s]->token_id;
        n_state->anchor_bol = states[old_s]->anchor_bol;
        n_state->anchor_eol = states[old_s]->anchor_eol;

        for (auto& [b_val, o_targ] : states[old_s]->transitions) {
            int t_new = p_to_new[s_to_p[o_targ]];
            if (t_new != 0) n_state->transitions[b_val] = t_new;
        }
        min_dfa[n_id] = std::move(n_state);
    }
    return min_dfa;
}

// ==============================================================
// 4. CODE GENERATOR & FACADE
// ==============================================================

/**
 * @class RegexCompiler
 * @brief High-level facade for defining lexing rules and compiling them into a standalone C++ Tokenizer class.
 */
class RegexCompiler {
private:
    /**
     * @struct Rule
     * @brief Internal tracking structure for registered regex rules.
     */
    struct Rule {
        std::string pattern;      /**< Regex pattern string. */
        int id;                   /**< Target token ID. */
        bool case_insensitive;    /**< Case insensitivity flag. */
        bool anchor_bol = false;  /**< Anchor at start-of-line flag. */
        bool anchor_eol = false;  /**< Anchor at end-of-line flag. */
    };
    std::vector<Rule> rules;      /**< Collection of registered lexing rules. */

public:
    /**
     * @struct RuleSpec
     * @brief Specification descriptor for bulk adding lexical rules.
     */
    struct RuleSpec {
        std::string pattern;      /**< Regex pattern string. */
        int token_id;             /**< Unique ID assigned to matched tokens. */
        bool case_insensitive = false; /**< Toggles case folding. */
        bool anchor_bol = false;  /**< Requires start-of-line match. */
        bool anchor_eol = false;  /**< Requires end-of-line match. */
    };

    /**
     * @brief Adds a single lexical rule to the compiler pipeline.
     * @param pattern The regular expression pattern.
     * @param token_id Integer ID returned when this token pattern is matched.
     * @param case_insensitive Optional flag enabling case-insensitive matching.
     * @param anchor_bol Requires rule match at the start of a line.
     * @param anchor_eol Requires rule match at the end of a line.
     */
    void addRule(const std::string& pattern, int token_id, bool case_insensitive = false, bool anchor_bol = false, bool anchor_eol = false) {
        rules.push_back({pattern, token_id, case_insensitive, anchor_bol, anchor_eol});
    }

    /**
     * @brief Adds multiple rules to the compiler in bulk.
     * @param rule_list Initializer list of RuleSpec descriptors.
     */
    void addRules(std::initializer_list<RuleSpec> rule_list) {
        for (const auto& rule : rule_list) {
            addRule(rule.pattern, rule.token_id, rule.case_insensitive, rule.anchor_bol, rule.anchor_eol);
        }
	}

    /**
     * @brief Compiles all rules and generates C++ source header code for a standalone Tokenizer class.
     * @param class_name Desired name for the emitted C++ class (defaults to "Tokenizer").
     * @return Complete C++ class header code as a string stream.
     */
    std::string generateCppClass(const std::string& class_name = "Tokenizer") {
        NFABuilder builder;
        NFAState* master = builder.createState();
        for (const auto& r : rules) {
            std::string pat = r.pattern;
            bool bol = r.anchor_bol;
            bool eol = r.anchor_eol;

            // Extract leading '^' anchor if present
            if (!pat.empty() && pat.front() == '^') {
                bol = true;
                pat.erase(0, 1);
            }
            // Extract trailing '$' anchor if present (and not escaped \$)
            if (pat.size() >= 1 && pat.back() == '$' && (pat.size() < 2 || pat[pat.size() - 2] != '\\')) {
                eol = true;
                pat.pop_back();
            }

            NFAFragment frag = builder.buildFromRegex(pat, r.case_insensitive);
            frag.end->is_accept = true;
            frag.end->token_id = r.id;
            frag.end->anchor_bol = bol;
            frag.end->anchor_eol = eol;
            master->epsilon_transitions.push_back(frag.start);
        }

        DFAConverter converter;
        std::vector<DFAState*> raw = converter.convertNFA(master);
        EquivalenceClassResult eq = computeClasses(raw);
        auto min_owners = minimizeDFA(raw, eq);
        std::vector<DFAState*> min_dfa;
        for(auto& s : min_owners) min_dfa.push_back(s.get());

        std::stringstream header_ss;
        
        header_ss << std::format(
R"(/**
 * @file {}.hpp
 * @brief Auto-Generated Tokenizer Class
 * Powered by Thompson NFA + Powerset DFA + Hopcroft Minimization
 */
#pragma once
#include <string>
#include <string_view>
#include <vector>
  
class {} {{
private:
    static inline constexpr int byte_to_class[256] = {{
        )", class_name, class_name);
        for (int i = 0; i < 256; ++i) {
            header_ss << std::format("{}{}", eq.byte_to_class[i], (i < 255 ? ", " : ""));
            if ((i + 1) % 16 == 0 && i < 255) {
                header_ss << std::format(R"(
        )");
            }
        }
        header_ss << R"(
    };

)";
        int num_states = min_dfa.size();
        header_ss << std::format(R"(    static inline constexpr int transition_table[{}][{}] = {{
)", num_states, eq.num_classes);
        for (int s = 0; s < num_states; ++s) {
            header_ss << "        {";
            for (int c = 0; c < eq.num_classes; ++c) {
                int target = 0;
                for (int b = 0; b < 256; ++b) {
                    if (eq.byte_to_class[b] == c) {
                        if (min_dfa[s]->transitions.count(b)) target = min_dfa[s]->transitions[b];
                        break;
                    }
                }
                header_ss << std::format("{}{}", target, (c < eq.num_classes - 1 ? ", " : ""));
            }
            header_ss << std::format("}}{}", (s < num_states - 1 ? ",\n" : "\n"));
        }
        header_ss << std::format("    }};\n\n");

        header_ss << std::format("    static inline constexpr int accept_table[{}] = {{\n        ", num_states);
        for (int s = 0; s < num_states; ++s) {
            header_ss << std::format("{}{}", (min_dfa[s]->is_accept ? min_dfa[s]->token_id : 0), (s < num_states - 1 ? ", " : ""));
            if ((s + 1) % 16 == 0 && s < num_states - 1) { 
                header_ss << R"(
        )";
            }
        }
        header_ss << R"(
    };
 
)";
        bool has_anchor_bol = false;
        bool has_anchor_eol = false;    
        for (int s = 0; s < num_states; ++s) {
            if (min_dfa[s]->is_accept && min_dfa[s]->anchor_bol) has_anchor_bol = true;
            if (min_dfa[s]->is_accept && min_dfa[s]->anchor_eol) has_anchor_eol = true;
        }
        bool has_anchor = has_anchor_bol || has_anchor_eol;

        if (has_anchor) {
            if (has_anchor_bol) {
            // Anchor Tables
            header_ss << std::format("    static inline constexpr bool anchor_bol_table[{}] = {{\n        ", num_states);
            for (int s = 0; s < num_states; ++s) {
                header_ss << std::format("{}{}", (min_dfa[s]->is_accept && min_dfa[s]->anchor_bol ? "true" : "false"), (s < num_states - 1 ? ", " : ""));
                if ((s + 1) % 16 == 0 && s < num_states - 1) {
                    header_ss << R"(
        )";
                }
            }
            header_ss << R"(
    };
            
)";
            }
            if (has_anchor_eol) {

                header_ss << std::format("    static inline constexpr bool anchor_eol_table[{}] = {{\n        ", num_states);
                for (int s = 0; s < num_states; ++s) {
                    header_ss << (min_dfa[s]->is_accept && min_dfa[s]->anchor_eol ? "true" : "false") << (s < num_states - 1 ? ", " : "");
                    if ((s + 1) % 16 == 0 && s < num_states - 1) header_ss << "\n        ";
                }
                header_ss << R"(
    };
            
)";
            }
        }

        header_ss << 
R"(public:
    /**
    * @struct Token
    * @brief Lexical token produced by the generated tokenizer.
    */    
    struct Token {
        int id;           /**< Matched token rule identifier. */
        std::string text; /**< Lexeme text content. */
        size_t position;  /**< Zero-based byte offset in source string. */
        size_t line;      /**< One-based line number. */
        size_t col;       /**< One-based column offset. */
        int file;         /**< Source file descriptor/identifier. */

        [[nodiscard]] bool is(int k) const { return id == k; }
        [[nodiscard]] bool isNot(int k) const { return id != k; }
        [[nodiscard]] bool is(std::string_view s) const { return s == text; }
        [[nodiscard]] bool isNot(std::string_view s) const { return s != text; }
    };

    /**
    * @brief Tokenizes an input string into a stream of tokens.\n";
    * @param input Source text to analyze.\n";
    * @param file ID representing source file origin.\n";
    * @return Vector of matched Token objects.\n";
    */
    static std::vector<Token> tokenize(const std::string& input, int file) {
        std::vector<Token> tokens;
        size_t pos = 0;
        size_t current_line = 1;
        size_t current_column = 1;

        while (pos < input.size()) {
            size_t start_pos = pos;
            int current_state = 1;
            int last_accept_state = 0;
            size_t last_accept_pos = start_pos;

            while (pos < input.size()) {
                unsigned char byte = static_cast<unsigned char>(input[pos]);
                current_state = transition_table[current_state][byte_to_class[byte]];
                if (current_state == 0) break;
                pos++;
                if (accept_table[current_state] > 0) {
)";

        if (!has_anchor) {
            header_ss <<
R"(                    last_accept_state = current_state;
                    last_accept_pos = pos;
                }
)";

        }
        else {
            if (has_anchor_bol) {
                header_ss <<
R"(                    bool bol_ok = !anchor_bol_table[current_state] || (current_column == 1);
)";
            }
            if (has_anchor_eol) {
                header_ss <<

R"(                    bool eol_ok = !anchor_eol_table[current_state] || (pos >= input.size() || input[pos] == '\n' || input[pos] == '\r');
)";
            }
        

            if (has_anchor_bol && has_anchor_eol) {
                    header_ss <<

R"(                    if (bol_ok && eol_ok) {)";
            }
            else if (has_anchor_bol) {
                    header_ss <<
R"(                    if (bol_ok) {)"; 
            }
            else if (has_anchor_eol) {
                    header_ss <<
R"(                    if (eol_ok) {)"; 
            }

            header_ss <<
R"(
                        last_accept_state = current_state;
                        last_accept_pos = pos;
                    }
                }
)";

            }
            header_ss <<
R"(            
            }

            if (last_accept_state > 0) {
                std::string lexeme = input.substr(start_pos, last_accept_pos - start_pos);
                tokens.push_back({accept_table[last_accept_state], lexeme, start_pos, current_line, current_column, file});
                pos = last_accept_pos;
                
                for (char c : lexeme) {
                    if (c == '\n') { current_line++; current_column = 1; }
                    else { current_column++; }
                }
            } else {
                char bad_char = input[start_pos];
                tokens.push_back({-2, std::string(1, bad_char), start_pos, current_line, current_column, file});
                pos = start_pos + 1;
                
                if (bad_char == '\n') { current_line++; current_column = 1; }
                else { current_column++; }
            }
        }
        return tokens;
    }
};
)";
        return header_ss.str();
    }
};
