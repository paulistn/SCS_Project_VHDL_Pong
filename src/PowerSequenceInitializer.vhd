----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 11/17/2026 02:58:27 PM
-- Design Name: 
-- Module Name: PowerSequenceInitializer - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: 
-- 
-- Dependencies: 
-- 
-- Revision:
-- Revision 0.01 - File Created
-- Additional Comments:
-- 
----------------------------------------------------------------------------------


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity PowerSequenceInitializer is
  Port (rst : in STD_LOGIC;
           clk : in STD_LOGIC;
           init_done : out STD_LOGIC;
           pmoden : out STD_LOGIC;
           switch : in STD_LOGIC;
           res : out STD_LOGIC;
           timer_done : in STD_LOGIC;
           timer_start : out STD_LOGIC;          
           spi_byte : out STD_LOGIC_VECTOR(7 downto 0);
           spi_dc : out STD_LOGIC;
           spi_start : out STD_LOGIC;
           spi_done : in STD_LOGIC;
           vccen : out STD_LOGIC;
           idx : out STD_LOGIC_VECTOR(5 downto 0) );
end PowerSequenceInitializer;

architecture Behavioral of PowerSequenceInitializer is
type state_type is(IDLE, PMODEN_ON , RES_LOW, RES_HIGH, SEND_CMD, WAIT_SPI, LAST_BYTE, VCCEN_ON, DISPLAY_ON,WAIT_ON, DONE, SEND_OFF, WAIT_OFF, PMODEN_OFF, VCCEN_OFF);
signal state: state_type; 

constant ROM_LAST : integer := 37;
  type rom_t is array (0 to ROM_LAST) of std_logic_vector(7 downto 0);
  constant rom : rom_t := (
    x"FD", x"12", x"AE", x"A0", x"72", x"A1", x"00", x"A2", x"00", x"A4",
    x"A8", x"3F", x"AD", x"8E", x"B0", x"0B", x"B1", x"31", x"B3", x"F0",
    x"8A", x"64", x"8B", x"78", x"8C", x"64", x"BB", x"3A", x"BE", x"3E",
    x"87", x"06", x"81", x"91", x"82", x"50", x"83", x"7D");
    
signal idx_i: integer range 0 to ROM_LAST := 0;

begin

idx<=std_logic_vector(to_unsigned(idx_i,6));

prc: process (clk,rst)
begin
if rst='1' then
    state<=IDLE;
    idx_i<=0;
    init_done<='0';
    pmoden<='0';
    res<='0';
    vccen<='0';
    spi_byte<=(others=>'0');
    spi_dc<='0';
    spi_start<='0';
    timer_start<='0';
    elsif rising_edge(clk) then
        spi_start<='0';
        case state is 
        when IDLE =>
          init_done<='0';
          idx_i<=0;
          if switch='1' then state<=PMODEN_ON; 
                end if;
        when PMODEN_ON =>
          pmoden<='1';
          timer_start<='1';
          if (timer_done='1') then
            state<=RES_LOW;
           end if;
        when RES_LOW =>
            res<='0';
            timer_start<='1';
            if (timer_done='1') then
                state<=RES_HIGH;
            end if;
        when RES_HIGH=>
            res<='1';
            timer_start<='1';
            if (timer_done='1') then
              state<=SEND_CMD;
            end if;
        when SEND_CMD =>
            spi_byte <= rom(idx_i);
            timer_start<='0';
            spi_dc<= '0';
            spi_start<= '1';
            state<=WAIT_SPI;
        when WAIT_SPI=>
           if spi_done='1' then
            if idx_i=ROM_LAST then
                state<=VCCEN_ON;
            else 
                idx_i<=idx_i+1;
                state<=SEND_CMD;
            end if;
           end if;
         when VCCEN_ON =>
            vccen<='1';
            state<=DISPLAY_ON;
         when DISPLAY_ON =>
            spi_byte <= x"AF";
            spi_dc<= '0';
            spi_start <='1';
            state<=WAIT_ON;
         when WAIT_ON=>
            timer_start<='1';
            if (spi_done='1' and timer_done='1') then
                state<=DONE;
            end if;
         when DONE=>
            init_done<='1';
            timer_start<='0';
            if switch='0' then
                state<=SEND_OFF;
            end if;
         when SEND_OFF=>
            spi_byte<=x"AE";
            init_done<='0';
            spi_dc<='0';
            spi_start<='1';
            state<=WAIT_OFF;
         when WAIT_OFF=>
            if spi_done='1' then
                state<=VCCEN_OFF;
            end if;
         when VCCEN_OFF=>
            vccen<='0';
            timer_start<='1';
            if timer_done='1' then
                state<=PMODEN_OFF;
            end if;
         when PMODEN_OFF=>
            pmoden<='0';
            timer_start<='0';
            state<=IDLE;
         end case;
    end if;
end process;

end Behavioral;