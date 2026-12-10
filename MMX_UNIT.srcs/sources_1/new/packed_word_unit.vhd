library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

-- Packed word multiplier unit (Figure 23): four shared signed 16 x 16 multipliers,
-- a PMULLW path (low halves of the products) and a PMADDWD path (two 32-bit sums).
entity packed_word_unit is
    Port (
        A  : in  STD_LOGIC_VECTOR(63 downto 0);
        B  : in  STD_LOGIC_VECTOR(63 downto 0);
        OP : in  STD_LOGIC_VECTOR(2 downto 0);
        R  : out STD_LOGIC_VECTOR(63 downto 0)
    );
end packed_word_unit;

architecture Structural of packed_word_unit is
    type product_array is array (0 to 3) of STD_LOGIC_VECTOR(31 downto 0);

    signal product : product_array;
    signal sum0    : STD_LOGIC_VECTOR(31 downto 0);
    signal sum1    : STD_LOGIC_VECTOR(31 downto 0);
    signal r_mullw : STD_LOGIC_VECTOR(63 downto 0);
    signal r_maddwd: STD_LOGIC_VECTOR(63 downto 0);
begin

    -- Four signed 16 x 16 multipliers, one per word lane
    MULTS: for i in 0 to 3 generate
        MULT: entity work.signed_mult16
            port map (
                A => A((i*16)+15 downto i*16),
                B => B((i*16)+15 downto i*16),
                P => product(i)
            );
    end generate MULTS;

    -- PMADDWD: two 32-bit adders for the adjacent products (wrap-around, no saturation)
    ADD_LOW: entity work.ripple_adder
        generic map ( N => 32 )
        port map (A => product(0), B => product(1), CIN => '0',
                  S => sum0, COUT => open);

    ADD_HIGH: entity work.ripple_adder
        generic map ( N => 32 )
        port map (A => product(2), B => product(3), CIN => '0',
                  S => sum1, COUT => open);

    -- PMULLW: low 16 bits of every product
    PMULLW_PATH: for i in 0 to 3 generate
        r_mullw((i*16)+15 downto i*16) <= product(i)(15 downto 0);
    end generate PMULLW_PATH;

    r_maddwd <= sum1 & sum0;

    -- Select the word result; codes 110 and 111 give zero
    R <= r_mullw  when OP = "100" else
         r_maddwd when OP = "101" else
         (others => '0');
end Structural;
