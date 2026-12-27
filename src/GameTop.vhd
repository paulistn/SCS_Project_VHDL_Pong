library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity GameTop is
    Port ( clk : in STD_LOGIC;
           rst : in STD_LOGIC;
           frame_done : in STD_LOGIC;
           render_done : in STD_LOGIC;
           init_done : in STD_LOGIC;
           btn_c : in STD_LOGIC;
           l_up : in STD_LOGIC;
           l_down : in STD_LOGIC;
           r_up : in STD_LOGIC;
           r_down : in STD_LOGIC;
           render_start : out STD_LOGIC;
           scene : out STD_LOGIC_VECTOR(1 downto 0);
           ball_x : out STD_LOGIC_VECTOR(6 downto 0);
           ball_y : out STD_LOGIC_VECTOR(5 downto 0);
           paddle_l_y :out STD_LOGIC_VECTOR( 5 downto 0);
           paddle_r_y : out STD_LOGIC_VECTOR(5 downto 0);
           score_l : out STD_LOGIC_VECTOR(1 downto 0);
           score_r : out STD_LOGIC_VECTOR(1 downto 0));
end GameTop;

architecture Behavioral of GameTop is

signal update: std_logic;
signal mode_scene: std_logic_vector(1 downto 0);

begin

game: entity work.GameLogic port map (clk=>clk, rst=>rst, frame_done=>frame_done, render_done=>render_done, mode_scene=>mode_scene, render_start=>render_start, scene=>scene, update=>update);

mode: entity work.Mode port map (clk=>clk, rst=>rst, update=>update, init_done=>init_done, btn_c=>btn_c, l_up=>l_up, l_down=>l_down, r_up=>r_up, r_down =>r_down , mode_scene=>mode_scene, ball_x=>ball_X, ball_y=>ball_y, paddle_l_y=>paddle_l_Y, paddle_r_y=>paddle_r_y, score_l=>score_l, score_r=>score_r);

end Behavioral;
