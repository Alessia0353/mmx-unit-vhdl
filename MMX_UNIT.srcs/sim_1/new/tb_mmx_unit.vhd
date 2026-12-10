library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

-- Directed self-checking testbench: the 14 vectors of Table 12
-- (worked examples of Chapter 3, unused codes and boundary cases).
entity tb_mmx_unit is
end tb_mmx_unit;

architecture Test of tb_mmx_unit is

    signal A  : STD_LOGIC_VECTOR(63 downto 0) := (others => '0');
    signal B  : STD_LOGIC_VECTOR(63 downto 0) := (others => '0');
    signal OP : STD_LOGIC_VECTOR(2 downto 0)  := (others => '0');
    signal R  : STD_LOGIC_VECTOR(63 downto 0);

    type test_vector is record
        name     : string(1 to 24);
        op       : STD_LOGIC_VECTOR(2 downto 0);
        a, b     : STD_LOGIC_VECTOR(63 downto 0);
        expected : STD_LOGIC_VECTOR(63 downto 0);
    end record;
    type test_array is array (natural range <>) of test_vector;

    constant TESTS : test_array := (
        ("PADDB example           ", "000", x"C805FA7F10FF8009", x"5009140110018005", x"180E0E802000000E"),
        ("PADDUSB example         ", "001", x"C805FA7F10FF8009", x"5009140110018005", x"FF0EFF8020FFFF0E"),
        ("PSUBB example           ", "010", x"C805FA7F10FF8009", x"5009140110018005", x"78FCE67E00FE0004"),
        ("PSUBUSB example         ", "011", x"C805FA7F10FF8009", x"5009140110018005", x"7800E67E00FE0004"),
        ("PMULLW example          ", "100", x"8000012CFFFC0003", x"800000C800070005", x"0000EA60FFE4000F"),
        ("PMADDWD example         ", "101", x"8000012CFFFC0003", x"800000C800070005", x"4000EA60FFFFFFF3"),
        ("Unused code 110         ", "110", x"C805FA7F10FF8009", x"5009140110018005", x"0000000000000000"),
        ("Unused code 111         ", "111", x"C805FA7F10FF8009", x"5009140110018005", x"0000000000000000"),
        ("PADDB boundary 255+1    ", "000", x"FFFFFFFFFFFFFFFF", x"0101010101010101", x"0000000000000000"),
        ("PADDUSB boundary 255+1  ", "001", x"FFFFFFFFFFFFFFFF", x"0101010101010101", x"FFFFFFFFFFFFFFFF"),
        ("PSUBB boundary 0-1      ", "010", x"0000000000000000", x"0101010101010101", x"FFFFFFFFFFFFFFFF"),
        ("PSUBUSB boundary 0-1    ", "011", x"0000000000000000", x"0101010101010101", x"0000000000000000"),
        ("PMULLW boundary         ", "100", x"8000FFFF8000FFFF", x"8000000180000001", x"0000FFFF0000FFFF"),
        ("PMADDWD overflow case   ", "101", x"8000800080008000", x"8000800080008000", x"8000000080000000")
    );

    function to_hex(v : STD_LOGIC_VECTOR(63 downto 0)) return string is
        constant DIGITS : string(1 to 16) := "0123456789ABCDEF";
        variable result : string(1 to 16);
        variable nibble : integer;
    begin
        for i in 0 to 15 loop
            nibble := 0;
            for k in 3 downto 0 loop
                nibble := nibble * 2;
                if v(60 - 4*i + k) = '1' then
                    nibble := nibble + 1;
                end if;
            end loop;
            result(i + 1) := DIGITS(nibble + 1);
        end loop;
        return result;
    end function;

begin

    DUT: entity work.mmx_unit
        port map (A => A, B => B, OP => OP, R => R);

    process
        variable errors : integer := 0;
    begin
        for t in TESTS'range loop
            A  <= TESTS(t).a;
            B  <= TESTS(t).b;
            OP <= TESTS(t).op;
            wait for 10 ns;

            if R /= TESTS(t).expected then
                errors := errors + 1;
                report "FAILED " & TESTS(t).name & " got " & to_hex(R) &
                       " expected " & to_hex(TESTS(t).expected)
                    severity error;
            end if;
        end loop;

        if errors = 0 then
            report "All MMX tests completed. 14 directed vectors passed." severity note;
        else
            report "MMX directed tests finished with " & integer'image(errors) & " error(s)." severity error;
        end if;
        wait;
    end process;

end Test;
