library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

-- One-bit full adder (Figure 20 a). The only place where the logic of addition appears.
entity full_adder is
    Port (
        a    : in  STD_LOGIC;
        b    : in  STD_LOGIC;
        cin  : in  STD_LOGIC;
        s    : out STD_LOGIC;
        cout : out STD_LOGIC
    );
end full_adder;

architecture Dataflow of full_adder is
    signal p : STD_LOGIC;   -- propagate
begin
    p    <= a xor b;
    s    <= p xor cin;
    cout <= (a and b) or (p and cin);
end Dataflow;
