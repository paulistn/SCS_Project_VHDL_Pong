library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity InputCond is
    Generic ( STABLE_CYCLES : integer := 1_000_000 ); --10 ms at 100 MHz
    Port ( clk : in STD_LOGIC;
           rst : in STD_LOGIC;
           din : in STD_LOGIC;
           dout : out STD_LOGIC);
end InputCond;

architecture Behavioral of InputCond is

signal s1, s2 : std_logic := '0'; --synchronizer
signal q : std_logic := '0'; --accepted value
signal cnt : integer range 0 to STABLE_CYCLES := 0;

begin

process(clk)
begin
    if rising_edge(clk) then
        if rst = '1' then
            s1 <= '0';
            s2 <= '0';
            q <= '0';
            cnt <= 0;
        else
            s1 <= din;
            s2 <= s1;
            if s2 = q then
                cnt <= 0; --nothing new or it bounced back
            elsif cnt = STABLE_CYCLES - 1 then
                q <= s2; --different for long enough -> accept
                cnt <= 0;
            else 
                cnt <= cnt + 1;
            end if;
        end if;
    end if;
end process;

dout <= q;

end Behavioral;
