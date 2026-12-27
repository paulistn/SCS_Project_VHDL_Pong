library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity TopModule is
    Port ( clk : in STD_LOGIC;
           rstn : in STD_LOGIC; --active low(CPU RESET) -> gives 0 when pressed
           sw : in STD_LOGIC;
           btnl : in STD_LOGIC;
           btnr : in STD_LOGIC;
           btnu : in STD_LOGIC;
           btnd : in STD_LOGIC;
           btnc : in STD_LOGIC;
           vccen : out STD_LOGIC;
           pmoden : out STD_LOGIC;
           res : out STD_LOGIC;
           sck : out STD_LOGIC;
           cs : out STD_LOGIC;
           dc : out STD_LOGIC;
           copi : out STD_LOGIC);
end TopModule;

architecture Behavioral of TopModule is

signal rst, sw_d, btnu_d, btnd_d, btnl_d, btnr_d, btnc_d, frame_done, render_done, init_done, render_start, we, spi_done, spi_dc_streamer, spi_start_streamer, timer_start, timer_done, spi_dc_init, spi_start_init, spi_start, spi_dc : std_logic;
signal scene, score_l, score_r : std_logic_vector(1 downto 0);
signal ball_x : std_logic_vector(6 downto 0);
signal ball_y, paddle_l_y, paddle_r_y : std_logic_vector(5 downto 0);
signal wr_addr, rd_addr : std_logic_vector(12 downto 0);
signal wr_data, rd_data : std_logic_vector(15 downto 0);
signal spi_byte_streamer, spi_byte_init, spi_byte : std_logic_vector(7 downto 0);

begin

rst <= not rstn;

db_sw: entity work.InputCond port map(
    clk => clk, 
    rst => rst, 
    din => sw, 
    dout => sw_d
);

db_u: entity work.InputCond port map(
    clk => clk, 
    rst => rst, 
    din => btnu, 
    dout => btnu_d
);

db_d: entity work.InputCond port map(
    clk => clk, 
    rst => rst, 
    din => btnd, 
    dout => btnd_d
);

db_l: entity work.InputCond port map(
    clk => clk, 
    rst => rst, 
    din => btnl, 
    dout => btnl_d
);

db_r: entity work.InputCond port map(
    clk => clk, 
    rst => rst, 
    din => btnr, 
    dout => btnr_d
);

db_c: entity work.InputCond port map(
    clk => clk, 
    rst => rst, 
    din => btnc, 
    dout => btnc_d
);

gt: entity WORK.GameTop port map(
    clk => clk,
    rst => rst,
    frame_done => frame_done,
    render_done => render_done,
    init_done => init_done,
    btn_c => btnc_d,
    l_up => btnu_d,
    l_down => btnl_d,
    r_up => btnr_d,
    r_down => btnd_d,
    render_start => render_start,
    scene => scene,
    ball_x => ball_x,
    ball_y => ball_y,
    paddle_l_y => paddle_l_y,
    paddle_r_y => paddle_r_y,
    score_l => score_l,
    score_r => score_r
);

rndr: entity WORK.Renderer port map(
     clk => clk,
     rst => rst,
     render_start => render_start,
     scene => scene,
     ball_x => ball_x,
     ball_y => ball_y,
     paddle_l_y => paddle_l_y,
     paddle_r_y => paddle_r_y,
     score_l => score_l,
     score_r => score_r,
     render_done => render_done,
     we => we,
     wr_addr => wr_addr,
     wr_data => wr_data
);

fb: entity WORK.FrameBuffer port map(
    clk => clk,
    we => we,
    wr_addr => wr_addr,
    wr_data => wr_data,
    rd_addr => rd_addr,
    rd_data => rd_data
);

strm: entity WORK.PixelStreamer port map(
    clk => clk,
    rst => rst,
    rd_data => rd_data,
    render_done => render_done,
    init_done => init_done,
    spi_done => spi_done,
    rd_addr => rd_addr,
    frame_done => frame_done,
    spi_byte => spi_byte_streamer,
    spi_dc => spi_dc_streamer,
    spi_start => spi_start_streamer
);

tmr: entity WORK.Timer port map(
    clk => clk,
    rst => rst,
    timer_start => timer_start,
    timer_done => timer_done
);

init: entity WORK.PowerSequenceInitializer port map(
    rst => rst,
    clk => clk,
    init_done => init_done,
    pmoden => pmoden,
    switch => sw_d,
    res => res,
    timer_done => timer_done,
    timer_start => timer_start,      
    spi_byte => spi_byte_init,
    spi_dc => spi_dc_init,
    spi_start => spi_start_init,
    spi_done => spi_done,
    vccen => vccen
);

spicrtl: entity WORK.SPIController port map(
    spi_byte => spi_byte,
    spi_start => spi_start,
    spi_dc => spi_dc,
    clk => clk,
    rst => rst,
    cs => cs,
    sck => sck,
    copi => copi,
    dc => dc,
    spi_done => spi_done
);

spi_byte <= spi_byte_streamer when init_done = '1' else spi_byte_init;
spi_start <= spi_start_streamer when init_done = '1' else spi_start_init;
spi_dc <= spi_dc_streamer when init_done = '1' else spi_dc_init;

end Behavioral;
