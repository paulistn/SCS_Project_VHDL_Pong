library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity Renderer is
    Port ( clk : in STD_LOGIC;
           rst : in STD_LOGIC;
           render_start : in STD_LOGIC;
           scene : in STD_LOGIC_VECTOR(1 downto 0);
           ball_x : in STD_LOGIC_VECTOR(6 downto 0);
           ball_y : in STD_LOGIC_VECTOR(5 downto 0);
           paddle_l_y : in STD_LOGIC_VECTOR(5 downto 0);
           paddle_r_y : in STD_LOGIC_VECTOR(5 downto 0);
           score_l : in STD_LOGIC_VECTOR(1 downto 0);
           score_r : in STD_LOGIC_VECTOR(1 downto 0);
           render_done : out STD_LOGIC;
           we : out STD_LOGIC;
           wr_addr : out STD_LOGIC_VECTOR (12 downto 0); --96*64 = 6144 pixels to draw
           wr_data : out STD_LOGIC_VECTOR (15 downto 0));
end Renderer;

architecture Behavioral of Renderer is

type state_type is (IDLE, RUN, DONE);
signal state : state_type;

--PADDLES & BALL CONSTANTS:
constant paddle_w: integer:=2;
constant paddle_h: integer:=12;
constant paddle_l_x: integer:=1; --left paddle covers columns 1, 2
constant paddle_r_x: integer:=93; --right paddle covers columns 93, 94
constant ball_size: integer:=2; --2x2

--COLOUR CONSTANTS:
constant white : std_logic_vector(15 downto 0) := x"FFFF";
constant black : std_logic_vector(15 downto 0) := x"0000";
constant yellow : std_logic_vector(15 downto 0) := x"FFEF";
constant green : std_logic_vector(15 downto 0) := x"8E60";
constant blue : std_logic_vector(15 downto 0) := x"0194";

--SIGNALS:
signal x : integer range 0 to 95 := 0;
signal y : integer range 0 to 63 := 0;
signal addr : unsigned(12 downto 0) := (others => '0');
signal colour : std_logic_vector(15 downto 0);

--scores as small squares (one per point, up to 3)
--a pixel is inside a rectangle when x >= rx and x < rx + w and y >= ry and y < ry + h
function in_rectangle(px, py, rx, ry, rw, rh : integer) return boolean is
begin
    return px >= rx and px < rx + rw and py >= ry and py < ry + rh;
end function;

begin

--the colour of a (x, y) pixel is decided form the scene and the game numbers
colour_proc: process(x, y, scene, ball_x, ball_y, paddle_l_y, paddle_r_y, score_l, score_r)
    variable bx, by, pl, pr, sl, sr : integer;
    variable c : std_logic_vector(15 downto 0);
begin
    bx := to_integer(unsigned(ball_x));
    by := to_integer(unsigned(ball_y));
    pl := to_integer(unsigned(paddle_l_y));
    pr := to_integer(unsigned(paddle_r_y));
    sl := to_integer(unsigned(score_l));
    sr := to_integer(unsigned(score_r));
    c := black;
    case scene is
        when "00" =>
            c := black;
            if in_rectangle(x, y, paddle_l_x, pl, paddle_w, paddle_h) or
               in_rectangle(x, y, paddle_r_x, pr, paddle_w, paddle_h) or
               in_rectangle(x, y, bx, by, ball_size, ball_size) then
                c := white;
            end if;
        when "11" =>
            if sl = 3 then 
                c := green;
            else
                c := blue;
            end if;
        when others =>
            if in_rectangle(x, y, paddle_l_x, pl, paddle_w, paddle_h) or
               in_rectangle(x, y, paddle_r_x, pr, paddle_w, paddle_h) or
               in_rectangle(x, y, bx, by, ball_size, ball_size) then
                c := white;
            end if;
            for i in 0 to 2 loop
                if i < sl and in_rectangle(x, y, 4 + 6*i, 2, 4, 3) then 
                    c := yellow;
                end if;
                if i < sr and in_rectangle(x, y, 88 - 6*i, 2, 4, 3) then 
                    c := yellow;
                end if;
            end loop;
    end case;
    colour <= c;
end process;
     

fsm: process(rst, clk)
begin
    if rst = '1' then
        state <= IDLE;
        x <= 0;
        y <= 0;
        addr <= (others => '0');
        we <= '0';
        render_done <= '0';
    elsif rising_edge(clk) then
        we <= '0';
        render_done <= '0';
        case state is 
            when IDLE =>
                x <= 0;
                y <= 0;
                addr <= (others => '0');
                if render_start = '1' then
                    state <= RUN;
                end if;
            when RUN =>
                we <= '1';
                wr_addr <= std_logic_vector(addr);
                wr_data <= colour;
                addr <= addr + 1;
                if x = 95 then
                    x <= 0;
                    if y = 63 then
                        state <= DONE;
                    else
                        y <= y + 1;
                    end if;
                else
                    x <= x + 1;
                end if;
            when DONE =>
                render_done <= '1';
                state <= IDLE;
        end case;
    end if;
end process;
           

end Behavioral;
