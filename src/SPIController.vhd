library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity SPIController is
    Port ( spi_byte : in STD_LOGIC_VECTOR (7 downto 0);
           spi_start : in STD_LOGIC;
           spi_dc : in STD_LOGIC;
           clk : in STD_LOGIC;
           rst : in STD_LOGIC;
           cs : out STD_LOGIC;
           sck : out STD_LOGIC;
           copi : out STD_LOGIC;
           dc : out STD_LOGIC;
           spi_done : out STD_LOGIC);
end SPIController;

architecture Behavioral of SPIController is

type state_type is(IDLE, LOAD, SCK_LOW, SCK_HIGH, FINISH);
signal state: state_type; 

constant half_div: integer:=50; --half_div = clk_frequency/(2*sck speed) (am luat sck speed 1)
signal tick_cnt: integer range 0 to HALF_DIV-1:=0;
signal half_tick: std_logic;

signal shift_reg: std_logic_vector(7 downto 0);
signal bit_cnt: integer range 0 to 8:=0;
signal dc_reg: std_logic;

begin
half_tick<='1' when tick_cnt=half_div-1 else '0';

prc: process (clk, rst)
begin
  if rst='1' then
    state <= IDLE;
    tick_cnt <= 0;
    shift_reg <= (others =>'0');
    bit_cnt <= 0;
    dc_reg <= '0';
    cs <= '1';
    sck <= '1';
    copi <= '0';
    dc <= '0';
    spi_done <= '0';
  elsif rising_edge(clk) then
    if state=IDLE or half_tick = '1' then
      tick_cnt <= 0;
    else
      tick_cnt <= tick_cnt+1;
    end if;
    case state is
      when IDLE=>
        cs<='1';
        sck<='1';
        spi_done<='0';
        if spi_start='1' then
          state<=LOAD;
        end if;
      when LOAD =>
        cs<='0';
        sck<='1';
        shift_reg<=spi_byte;
        bit_cnt<=0;
        dc_reg<=spi_dc;
        dc<=spi_dc;
        if half_tick='1' then
          state <= SCK_LOW;
        end if;
      when SCK_LOW =>
        cs<='0';
        sck<='0';
        copi<=shift_reg(7-bit_cnt);
        dc<=dc_reg;
        if half_tick='1' then
          state<=SCK_HIGH;
        end if;
      when SCK_HIGH =>
        cs<='0';
        sck<='1';
        dc<=dc_reg;
        if half_tick='1' then
          bit_cnt<= bit_cnt+1;
          if bit_cnt=7 then
            state<=FINISH;
          else
            state<=SCK_LOW;
          end if;
        end if;
      when FINISH =>
        cs<='1';
        sck<='1';
        dc<=dc_reg;
        spi_done<='1';
        state<=IDLE;
    end case;
  end if;
end process;

end Behavioral;
