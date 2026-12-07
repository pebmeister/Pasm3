#define _USE_MATH_DEFINES
#include <iostream>
#include <cmath>
#include <iomanip>
#include <cstdint>
#include <format>
#include <exceptions>

uint32_t floatToFix16_16(float value);

int creatatble () {
    const int TABLE_SIZE = 256;
    const double SCALE = 65536.0; // 2^16 for 16.16 fixed-point

    std::cout << "; ========================================\n";
    std::cout << "; 16.16 Fixed-Point Sine Table (256 entries)\n";
    std::cout << "; Formatted for pasm (.word pairs: Frac, Int)\n";
    std::cout << "; ========================================\n";
    std::cout << "SineTable:\n";

    for (int i = 0; i < TABLE_SIZE; ++i) {
        // Map 0..255 linearly across a full circle (0 to 2*PI)
        double angle = (i * 2.0 * M_PI) / TABLE_SIZE;
        double sinVal = std::sin(angle);
        
        // Scale to 16.16 and cast to a 32-bit signed integer
        int32_t fixedVal = static_cast<int32_t>(std::round(sinVal * SCALE));
        int32_t fixed2Val = floatToFix16_16(sinVal * SCALE);
        
        if (fixedVal != fixed2Val) {
            throw std::runtime_error(std::format("{} != {}\n", fixedVal, fixed2Val);
        }
        
        // Split into two 16-bit words (Little-endian: low word first, high word second)
        uint16_t lowWord = static_cast<uint16_t>(fixedVal & 0xFFFF);
        uint16_t highWord = static_cast<uint16_t>((fixedVal >> 16) & 0xFFFF);

        // Print assembler lines using .word
        std::cout << 
            std::format("    .word ${:04X}, ${:04X} ; [{:03}] sin {:8.5f}\n", 
                lowWord, highWord, i, sinVal);
    }

    return 0;
}


uint32_t floatToFix16_16(float value)
{
    int32_t fixed = static_cast<int32_t>(
        std::round(value * 65536.0f)
    );

    return static_cast<uint32_t>(fixed);
}

int main()
{
    float values[] = {
        2,-1,3,0,
        4,2,-2,1,
        0,5,1,-4,
        -3,0,2,2
        
    };

    for (float value : values)
    {
        uint32_t hex = floatToFix16_16(value);

        auto l = hex & 0xFFFF;
        auto h = (hex >> 16) & 0xFFFF;
        
        std::cout <<
            std::format("    .word ${:04X}, ${:04X}    ; {}\n", l, h, value);
    }

    return 0;
}
