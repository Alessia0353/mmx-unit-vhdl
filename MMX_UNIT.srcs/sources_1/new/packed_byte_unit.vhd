library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity packed_byte_unit is
    Port (
        A  : in  STD_LOGIC_VECTOR(63 downto 0);
        B  : in  STD_LOGIC_VECTOR(63 downto 0);
        OP : in  STD_LOGIC_VECTOR(2 downto 0);
        R  : out STD_LOGIC_VECTOR(63 downto 0)
    );
end packed_byte_unit;

architecture Structural of packed_byte_unit is

    signal SUB : STD_LOGIC;
    signal SAT : STD_LOGIC;
    signal lane_results : STD_LOGIC_VECTOR(63 downto 0);

begin

    -- Select addition or subtraction
    SUB <= '1' when OP = "010" or OP = "011"
           else '0';

    -- Select normal or saturated operation
    SAT <= '1' when OP = "001" or OP = "011"
           else '0';

    -- Instantiate 8 byte lanes
    BYTE_LANES: for i in 0 to 7 generate

        BYTE: entity work.byte_lane
            port map (
                A   => A((i*8)+7 downto i*8),
                B   => B((i*8)+7 downto i*8),
                SUB => SUB,
                SAT => SAT,
                R   => lane_results((i*8)+7 downto i*8)
            );

    end generate BYTE_LANES;

    -- Output zero for instructions handled by another unit
    R <= lane_results when OP(2) = '0'
         else (others => '0');

end Structural;
