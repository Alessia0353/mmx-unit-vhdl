library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

-- N-bit ripple-carry adder built from N full_adder cells (Figure 20 b).
-- N = 8 in the byte lanes, N = 32 in the multipliers and the PMADDWD sums.
entity ripple_adder is
    Generic (
        N : integer := 8
    );
    Port (
        A    : in  STD_LOGIC_VECTOR(N-1 downto 0);
        B    : in  STD_LOGIC_VECTOR(N-1 downto 0);
        CIN  : in  STD_LOGIC;
        S    : out STD_LOGIC_VECTOR(N-1 downto 0);
        COUT : out STD_LOGIC
    );
end ripple_adder;

architecture Structural of ripple_adder is
    signal c : STD_LOGIC_VECTOR(N downto 0);   -- carry chain
begin
    c(0) <= CIN;

    FA_CHAIN: for i in 0 to N-1 generate
        FA: entity work.full_adder
            port map (
                a    => A(i),
                b    => B(i),
                cin  => c(i),
                s    => S(i),
                cout => c(i+1)
            );
    end generate FA_CHAIN;

    COUT <= c(N);
end Structural;
