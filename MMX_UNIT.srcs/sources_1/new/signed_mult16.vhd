library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

-- Signed 16 x 16 Baugh-Wooley array multiplier (Figure 24).
-- 256 AND/NAND partial-product gates, accumulated by a chain of sixteen 32-bit ripple_adder instances.
entity signed_mult16 is
    Port (
        A : in  STD_LOGIC_VECTOR(15 downto 0);
        B : in  STD_LOGIC_VECTOR(15 downto 0);
        P : out STD_LOGIC_VECTOR(31 downto 0)
    );
end signed_mult16;

architecture Structural of signed_mult16 is
    type row_array is array (0 to 15) of STD_LOGIC_VECTOR(31 downto 0);
    type acc_array is array (0 to 16) of STD_LOGIC_VECTOR(31 downto 0);

    signal row : row_array;   -- partial-product rows, row i shifted left by i
    signal acc : acc_array;   -- running sums of the adder chain
begin

    -- Correction constant of the Baugh-Wooley method: bits 16 and 31
    acc(0) <= (31 => '1', 16 => '1', others => '0');

    ROWS: for i in 0 to 15 generate

        COLS: for j in 0 to 15 generate
            -- partial products involving exactly one sign bit are inverted
            NEG: if (i = 15) xor (j = 15) generate
                row(i)(i+j) <= A(j) nand B(i);
            end generate NEG;
            POS: if not ((i = 15) xor (j = 15)) generate
                row(i)(i+j) <= A(j) and B(i);
            end generate POS;
        end generate COLS;

        -- zeros below bit i and above bit i+15
        ZEROS: for k in 0 to 31 generate
            Z: if k < i or k > i + 15 generate
                row(i)(k) <= '0';
            end generate Z;
        end generate ZEROS;

        -- accumulate the row: acc(i+1) = acc(i) + row(i)
        ADD: entity work.ripple_adder
            generic map ( N => 32 )
            port map (
                A    => acc(i),
                B    => row(i),
                CIN  => '0',
                S    => acc(i+1),
                COUT => open
            );
    end generate ROWS;

    P <= acc(16);
end Structural;
