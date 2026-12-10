library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
use IEEE.MATH_REAL.ALL;

-- Random self-checking testbench: 400 pseudo-random A, B and OP values.
-- The expected result comes from a behavioural reference model written with numeric_std,
-- independent of the structural unit under test.
entity tb_random is
end tb_random;

architecture Test of tb_random is

    constant NUM_VECTORS : integer := 400;

    signal A  : STD_LOGIC_VECTOR(63 downto 0) := (others => '0');
    signal B  : STD_LOGIC_VECTOR(63 downto 0) := (others => '0');
    signal OP : STD_LOGIC_VECTOR(2 downto 0)  := (others => '0');
    signal R  : STD_LOGIC_VECTOR(63 downto 0);

    -- reference model of the six instructions (Table 8)
    function reference(a, b : STD_LOGIC_VECTOR(63 downto 0);
                       op   : STD_LOGIC_VECTOR(2 downto 0)) return STD_LOGIC_VECTOR is
        variable r      : STD_LOGIC_VECTOR(63 downto 0) := (others => '0');
        variable x, y   : integer;
        variable value  : integer;
        variable p      : SIGNED(31 downto 0);
        type prod_array is array (0 to 3) of SIGNED(31 downto 0);
        variable prod   : prod_array;
    begin
        case op is
            when "000" | "001" | "010" | "011" =>
                for i in 0 to 7 loop
                    x := to_integer(unsigned(a(i*8+7 downto i*8)));
                    y := to_integer(unsigned(b(i*8+7 downto i*8)));
                    if op(1) = '0' then value := x + y; else value := x - y; end if;
                    if op(0) = '1' then                        -- unsigned saturation
                        if value > 255 then value := 255; end if;
                        if value < 0   then value := 0;   end if;
                    else                                       -- wrap-around
                        value := value mod 256;
                    end if;
                    r(i*8+7 downto i*8) := std_logic_vector(to_unsigned(value, 8));
                end loop;
            when "100" | "101" =>
                for i in 0 to 3 loop
                    prod(i) := signed(a(i*16+15 downto i*16)) * signed(b(i*16+15 downto i*16));
                end loop;
                if op = "100" then
                    for i in 0 to 3 loop
                        r(i*16+15 downto i*16) := std_logic_vector(prod(i)(15 downto 0));
                    end loop;
                else
                    p := prod(0) + prod(1);   -- wraps modulo 2^32
                    r(31 downto 0) := std_logic_vector(p);
                    p := prod(2) + prod(3);
                    r(63 downto 32) := std_logic_vector(p);
                end if;
            when others =>
                r := (others => '0');
        end case;
        return r;
    end function;

begin

    DUT: entity work.mmx_unit
        port map (A => A, B => B, OP => OP, R => R);

    process
        variable seed1, seed2 : positive := 42;
        variable rnd          : real;
        variable va, vb       : STD_LOGIC_VECTOR(63 downto 0);
        variable vop          : STD_LOGIC_VECTOR(2 downto 0);
        variable expected     : STD_LOGIC_VECTOR(63 downto 0);
        variable errors       : integer := 0;

        impure function random_bits(n : integer) return STD_LOGIC_VECTOR is
            variable bits : STD_LOGIC_VECTOR(n-1 downto 0);
        begin
            for k in 0 to n-1 loop
                uniform(seed1, seed2, rnd);
                if rnd > 0.5 then bits(k) := '1'; else bits(k) := '0'; end if;
            end loop;
            return bits;
        end function;
    begin
        for t in 1 to NUM_VECTORS loop
            va  := random_bits(64);
            vb  := random_bits(64);
            vop := random_bits(3);

            A  <= va;
            B  <= vb;
            OP <= vop;
            wait for 10 ns;

            expected := reference(va, vb, vop);
            if R /= expected then
                errors := errors + 1;
                report "Random vector " & integer'image(t) & " failed (OP = " &
                       integer'image(to_integer(unsigned(vop))) & ")" severity error;
            end if;
        end loop;

        if errors = 0 then
            report "All MMX tests completed. " & integer'image(NUM_VECTORS) &
                   " random vectors passed." severity note;
        else
            report "Random test finished with " & integer'image(errors) & " error(s)." severity error;
        end if;
        wait;
    end process;

end Test;
