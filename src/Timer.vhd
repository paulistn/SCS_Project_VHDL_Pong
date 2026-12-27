library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity Timer is
    Generic ( N : integer := 10_000_000 ); --100 ms at 100MHz
    Port ( clk : in STD_LOGIC;
           rst : in STD_LOGIC;
           timer_start : in STD_LOGIC;
           timer_done : out STD_LOGIC);
end Timer;

architecture Behavioral of Timer is

signal cnt : integer range 0 to N := 0;

begin

process(clk, rst)
begin
    if rst = '1' then
        cnt <= 0;
    elsif rising_edge(clk) then
        if timer_start = '0' then
            cnt <= 0; --clear the counter
        elsif cnt /= N then
            cnt <= cnt + 1;
        end if;
    end if;
end process;

timer_done <= '1' when (cnt = N and timer_start = '1') else '0';

end Behavioral;
