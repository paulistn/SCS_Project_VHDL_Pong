library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity PixelStreamer is
    Port ( clk : in STD_LOGIC;
           rst : in STD_LOGIC;
           rd_data : in STD_LOGIC_VECTOR (15 downto 0);
           render_done : in STD_LOGIC; --once the renderer had finished a new picture, it is safe to send it over spi
           init_done : in STD_LOGIC; --display needs to be powered up and configured before it can receive a picture
           spi_done : in STD_LOGIC; --the spi has finished sending the last byte
           rd_addr : out STD_LOGIC_VECTOR (12 downto 0);
           frame_done : out STD_LOGIC;
           spi_byte : out STD_LOGIC_VECTOR (7 downto 0);
           spi_dc : out STD_LOGIC;
           spi_start : out STD_LOGIC);
end PixelStreamer;

architecture Behavioral of PixelStreamer is

type state_type is (IDLE, SEND_WIN, WAIT_WIN, READ_PIX, WAIT_RAM, SEND_HI, WAIT_HI, SEND_LO, WAIT_LO, FINISH);
signal state : state_type;

--set column 0..95 and row 0..63 commands
type win_array_type is array (0 to 5) of std_logic_vector(7 downto 0);
constant win_array : win_array_type := (x"15", x"00", x"5F", x"75", x"00", x"3F");
constant win_last : integer := 5; --last window byte index

constant last_pixel : integer := 96*64 - 1; --6143

signal win_idx : integer range 0 to win_last := 0;
signal pix_cnt : unsigned(12 downto 0) := (others => '0');
signal picture_ready : STD_LOGIC;


begin

--memory address follows the pixel counter
rd_addr <= std_logic_vector(pix_cnt);

process(clk, rst)
begin
    if rst = '1' then
        state <= IDLE;
        frame_done <= '0';
        spi_byte <= x"00";
        spi_dc <= '0';
        spi_start <= '0';
        picture_ready <= '0';
        win_idx <= 0; 
        pix_cnt <= (others => '0');
    elsif rising_edge(clk) then
        spi_start <= '0'; 
        frame_done <= '0';
        case state is
            when IDLE =>
                if init_done = '1' and picture_ready = '1' then
                    picture_ready <= '0';
                    win_idx <= 0;
                    pix_cnt <= (others => '0');
                    state <= SEND_WIN;
                end if;
            when SEND_WIN =>
                spi_byte <= win_array(win_idx);
                spi_dc <= '0';
                spi_start <= '1';
                state <= WAIT_WIN;
            when WAIT_WIN =>
                if spi_done = '1' then
                    if win_idx = win_last then
                        state <= READ_PIX;
                    else 
                        win_idx <= win_idx + 1;
                        state <= SEND_WIN;
                    end if;
                end if;
            when READ_PIX =>
                state <= WAIT_RAM;
            when WAIT_RAM =>
                state <= SEND_HI;
            when SEND_HI =>
                spi_byte <= rd_data(15 downto 8);
                spi_dc <= '1';
                spi_start <= '1';
                state <= WAIT_HI;
            when WAIT_HI =>
                if spi_done = '1' then
                    state <= SEND_LO;
                end if;
            when SEND_LO =>
                spi_byte <= rd_data(7 downto 0);
                spi_dc <= '1';
                spi_start <= '1';
                state <= WAIT_LO;
            when WAIT_LO =>
                if spi_done = '1' then
                    if pix_cnt = to_unsigned(LAST_PIXEL, 13) then
                        state <= FINISH;
                    else 
                        pix_cnt <= pix_cnt + 1;
                        state <= READ_PIX;
                    end if;
                end if;
            when FINISH =>
                frame_done <= '1';
                state <= IDLE;
        end case;
        if render_done = '1' then
            picture_ready <= '1';
        end if;
        --if the power switch is turrned off while a frame is being sent
        if init_done = '0' then
            state <= IDLE;
            picture_ready <= '1'; --the frame restarts when the display is back
        end if;
    end if;
end process; 
                
end Behavioral;
