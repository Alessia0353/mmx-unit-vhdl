library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

-- Top level of the MMX arithmetic unit (Figure 17). Purely combinational.
--   OP  000 PADDB   001 PADDUSB   010 PSUBB   011 PSUBUSB
--       100 PMULLW  101 PMADDWD   110, 111 unused -> R = 0
entity mmx_unit is
    Port (
        A  : in  STD_LOGIC_VECTOR(63 downto 0);
        B  : in  STD_LOGIC_VECTOR(63 downto 0);
        OP : in  STD_LOGIC_VECTOR(2 downto 0);
        R  : out STD_LOGIC_VECTOR(63 downto 0)
    );
end mmx_unit;

architecture Structural of mmx_unit is
    signal byte_result : STD_LOGIC_VECTOR(63 downto 0);
    signal word_result : STD_LOGIC_VECTOR(63 downto 0);
begin
    -- Byte operations
    BYTE_UNIT: entity work.packed_byte_unit
        port map (A => A, B => B, OP => OP, R => byte_result);

    -- Word operations
    WORD_UNIT: entity work.packed_word_unit
        port map (A => A, B => B, OP => OP, R => word_result);

    -- Select the correct result
    R <= byte_result when OP(2) = '0'
         else word_result;
end Structural;
