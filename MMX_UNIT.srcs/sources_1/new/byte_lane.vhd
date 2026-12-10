library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

-- One packed-byte lane slice (Figure 19): conditional inverter, 8-bit ripple_adder and
-- the unsigned saturation stage. SUB = 1 -> A - B, SAT = 1 -> clamp to 00h / FFh.
entity byte_lane is
    Port (
        A   : in  STD_LOGIC_VECTOR(7 downto 0);
        B   : in  STD_LOGIC_VECTOR(7 downto 0);
        SUB : in  STD_LOGIC;
        SAT : in  STD_LOGIC;
        R   : out STD_LOGIC_VECTOR(7 downto 0)
    );
end byte_lane;

architecture Structural of byte_lane is
    signal b_in      : STD_LOGIC_VECTOR(7 downto 0);
    signal sum       : STD_LOGIC_VECTOR(7 downto 0);
    signal carry     : STD_LOGIC;
    signal ovf       : STD_LOGIC;
    signal clamp     : STD_LOGIC;
    signal clamp_val : STD_LOGIC_VECTOR(7 downto 0);
begin
    -- Conditional inverter: B xor SUB on every bit
    b_in <= B xor (7 downto 0 => SUB);

    -- 8-bit adder; CIN = SUB completes A + (not B) + 1
    ADDER: entity work.ripple_adder
        generic map ( N => 8 )
        port map (
            A    => A,
            B    => b_in,
            CIN  => SUB,
            S    => sum,
            COUT => carry
        );

    -- Saturation stage
    ovf       <= carry xor SUB;          -- result outside 0..255
    clamp     <= ovf and SAT;            -- saturate only when requested
    clamp_val <= (others => not SUB);    -- FF for addition, 00 for subtraction

    R <= clamp_val when clamp = '1' else sum;
end Structural;
