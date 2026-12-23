library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity FrameBuffer is
    Port ( clk : in STD_LOGIC;
           we : in STD_LOGIC;
           wr_addr : in STD_LOGIC_VECTOR (12 downto 0);
           wr_data : in STD_LOGIC_VECTOR (15 downto 0);
           rd_addr : out STD_LOGIC_VECTOR (12 downto 0);
           rd_data : out STD_LOGIC_VECTOR (15 downto 0));
end FrameBuffer;

architecture Behavioral of FrameBuffer is

type ram_type is array (0 to 6143) of std_logic_vector(15 downto 0);
signal ram : ram_type := (others => (others => '0'));

begin

process(clk)
begin
    if rising_edge(clk) then
        if we = '1' then
            ram(to_integer(unsigned(wr_addr))) <= wr_data;
        end if;
        rd_data <= ram(to_integer(unsigned(rd_addr)));
    end if;
end process;

end Behavioral;
