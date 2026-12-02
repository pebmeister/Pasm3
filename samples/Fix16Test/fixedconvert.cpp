#include <iostream>
#include <iomanip>
#include <cstdint>
#include <cmath>
#include <format>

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
