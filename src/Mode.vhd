library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity Mode is
    Port ( clk : in STD_LOGIC;
           rst : in STD_LOGIC;
           update : in STD_LOGIC;
           init_done : in STD_LOGIC;
           btn_c : in STD_LOGIC;
           l_up : in STD_LOGIC;
           l_down : in STD_LOGIC;
           r_up : in STD_LOGIC;
           r_down : in STD_LOGIC;
           mode_scene : out STD_LOGIC_VECTOR (1 downto 0);
           ball_x : out STD_LOGIC_VECTOR (6 downto 0);
           ball_y : out STD_LOGIC_VECTOR (5 downto 0);
           paddle_l_y : out STD_LOGIC_VECTOR (5 downto 0);
           paddle_r_y : out STD_LOGIC_VECTOR (5 downto 0);
           score_l : out STD_LOGIC_VECTOR (1 downto 0);
           score_r : out STD_LOGIC_VECTOR (1 downto 0));
end Mode;

architecture Behavioral of Mode is

type state_type is (TITLE, SERVE, PLAY, MISS, GAME_END);
signal state: state_type;

constant S_TITLE :std_logic_vector(1 downto 0):="00";
constant S_SERVE :std_logic_vector(1 downto 0):="01";
constant S_PLAY :std_logic_vector(1 downto 0):="10";
constant S_END :std_logic_vector(1 downto 0):="11";

--BTNC is read as a level, once per frame (16 ms). A press lasts 100 ms or more, so the same press passes through GAME_END -> TITLE -> SERVE and the title screen never shows. Detect the press edge once per frame
signal btn_prev: std_logic:='0';
signal btn_press: std_logic;

--SCREEN CONSTANTS:

--limite ecran
constant screen_w: integer:=96;
constant screen_h: integer:=64;

--paddle specs idk??
constant paddle_w: integer:=2;
constant paddle_h: integer:=12;
constant paddle_l_x: integer:=1; --left paddle covers columns 1, 2
constant paddle_r_x: integer:=93; --right paddle covers columns 93, 94
constant paddle_speed: integer:=2; --pixels a paddle moves per frame while a button is held

--ball specs
constant ball_size: integer:=2; --2x2
constant ball_speed: integer:=1; --pixels the ball moves per frame, in each axis

--winning score
constant win_score: integer:=3;

--poz initiale
constant ball_x0: integer:=47; --2 pixels wide: ocupies 47 & 48 at start
constant ball_y0: integer:=31; --2 pixels wide: ocupies 31 & 32 at start
constant paddles_y0: integer:=26; --12 pixels long: 26 to 37

--SCREEN SIGNALS:

signal ball_x_i: integer range 0 to screen_w-ball_size := ball_x0; --top-left corner on x
signal ball_y_i: integer range 0 to screen_h-ball_size := ball_y0; --top-left corner on y
signal ball_dx: integer range -2 to 2 := ball_speed; --ball velocity in pixels per frame. The sign gives the direction: dx > 0 is right, dx < 0 is left, dy > 0 is down, dy < 0 is up
signal ball_dy: integer range -2 to 2 := ball_speed;
signal paddle_l_i: integer range 0 to screen_h-paddle_h := paddles_y0; --left paddle top row
signal paddle_r_i: integer range 0 to screen_h-paddle_h := paddles_y0; --right paddle top row
signal score_l_i: integer range 0 to win_score := 0;
signal score_r_i: integer range 0 to win_score := 0;
signal serve_cnt: integer range 0 to 60 := 0;
signal scored: std_logic:='0'; --0 for left, 1 for right

begin
--conversie in std logic vec
ball_x <= std_logic_vector(to_unsigned(ball_x_i, 7));
ball_y <= std_logic_vector(to_unsigned(ball_y_i, 6));
paddle_l_y <= std_logic_vector(to_unsigned(paddle_l_i, 6));
paddle_r_y <= std_logic_vector(to_unsigned(paddle_r_i, 6));
score_l <= std_logic_vector(to_unsigned(score_l_i, 2));
score_r <= std_logic_vector(to_unsigned(score_r_i, 2));

btn_press <= btn_c and not btn_prev;

proc: process(clk, rst)
begin
    if rst='1' then
        state <= TITLE;
        ball_x_i <= ball_x0;
        ball_y_i <= ball_y0;
        ball_dx <= ball_speed;
        ball_dy <= ball_speed;
        paddle_l_i <= paddles_y0;
        paddle_r_i <= paddles_y0;
        score_l_i <= 0;
        score_r_i <= 0;
        scored <= '0';
        serve_cnt <= 0;
        btn_prev <= '0';
    elsif rising_edge(clk) then
        if update='1' then
            btn_prev <= btn_c;
            if state=SERVE or state=PLAY then
                if l_up='1' and paddle_l_i >= paddle_speed then 
                    --allowed if the top is at least 2 (so it can't go below 0). It moves 2 rows up.
                    paddle_l_i <= paddle_l_i-paddle_speed;
                elsif l_down='1' and paddle_l_i + paddle_h + paddle_speed <= screen_h then
                    --the paddle moves 2 rows down only if its bottom edge after the move (top + 2 + 12) is at most 64. That makes the last allowed position top = 52
                    paddle_l_i <= paddle_l_i + paddle_speed;
                end if;
                if r_up='1' and paddle_r_i >= paddle_speed then 
                    paddle_r_i <= paddle_r_i-paddle_speed;
                elsif r_down='1' and paddle_r_i + paddle_h + paddle_speed <= screen_h then
                    paddle_r_i <= paddle_r_i + paddle_speed;
                end if;
            end if;
            case state is 
                when TITLE =>
                    --reset the score
                    score_l_i <= 0;
                    score_r_i <= 0;
                    --reset the paddle positions
                    paddle_l_i <= paddles_y0; 
                    paddle_r_i <= paddles_y0;
                    serve_cnt <= 0;
                    if btn_press='1' and init_done='1' then
                        state <= SERVE;
                    end if;
                when SERVE =>
                    --every frame, the ball is put back in the center
                    ball_x_i <= ball_x0;
                    ball_y_i <= ball_y0;
                    if scored = '1' then --if right scored, serve towards left
                        ball_dx <= -ball_speed;
                    else --if left scored, serve towards right
                        ball_dx <= ball_speed;
                    end if;
                    --down
                    ball_dy <= ball_speed;
                   if serve_cnt=60 then
                        state <= PLAY;
                    else
                        serve_cnt <= serve_cnt+1;
                   end if;
                when PLAY =>
                    serve_cnt <= 0;
                    --VERICAL MOVEMENT:
                    --bounce on the top border or bottom border (ball_y_i+ball_dy is where the position of the ball's top would be after this frame)
                    if (ball_y_i+ball_dy < 0) or (ball_y_i+ball_dy+ball_size > screen_h) then
                        --if that is above the screen (< 0), or the bottom would be below it (+ 2 > 64), the ball flips its vertical direction and does not move this frame
                        ball_dy <= -ball_dy;
                    else 
                        --otherwise it moves
                        ball_y_i <= ball_y_i+ball_dy;
                    end if;
                    --HORIZONTAL MOVEMENT
                    --if condition translation : ball moving left , ball is in front of the paddle not behind it, on the next move it would be on top of it, the ball's bottom beow paddle's top, ball's top is above paddle's bottom
                    if ball_dx < 0 and ball_x_i >= paddle_l_x+paddle_w and ball_x_i+ball_dx < paddle_l_x+paddle_w and ball_y_i+ball_size > paddle_l_i and ball_y_i < paddle_l_i+paddle_h then
                        --if the ball moves left, the left edge is curently at column 3 or more(in front of the paddle not behind it), after this frame it would be at column 2 or less, the ball's bottom is below the paddle's top, and the ball's top is above the paddle's bottom (they overlap vertically)
                        --if all of these are true, the ball turns right and does not move this frame
                        ball_dx <= ball_speed;
                    elsif ball_dx > 0 and ball_x_i+ball_size <= paddle_r_x and ball_x_i+ball_size+ball_dx > paddle_r_x and ball_y_i+ball_size > paddle_r_i and ball_y_i < paddle_r_i+paddle_h then
                        --it is the mirror image
                        ball_dx <= -ball_speed;
                    elsif ball_x_i+ball_dx < 0 then --ball left screen on the left
                        scored <= '1';
                        state <= MISS;
                    elsif ball_x_i+ball_size+ball_dx>screen_w then  --ball left screen on the right
                        scored<='0';
                        state <= MISS;
                    else 
                        ball_x_i <= ball_x_i+ball_dx; --otherwise the ball just moves
                    end if;
                when MISS =>
                    if scored='0' then
                        score_l_i <= score_l_i+1;
                        if score_l_i+1 = win_score then
                            state <= GAME_END;
                        else state <= SERVE;
                    end if;
                    else 
                        score_r_i <= score_r_i+1;
                    if score_r_i+1=win_score then
                        state <= GAME_END;
                    else state <= SERVE;
                        end if;
                    end if;  
                when GAME_END=>
                    if btn_press='1' then
                        state <= TITLE;
                    end if;  
            end case;
        end if;
    end if;
end process;

mode_scene <= S_TITLE when state=TITLE else
              S_SERVE when state=SERVE else
              S_END when state=GAME_END else
              S_PLAY;

end Behavioral;
