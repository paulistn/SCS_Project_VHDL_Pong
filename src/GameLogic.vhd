library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity GameLogic is
    Port ( rst : in STD_LOGIC;
           clk: in STD_LOGIC;
           frame_done: in STD_LOGIC;
           render_done: in std_logic;
           mode_scene: in std_logic_vector(1 downto 0);
           render_start: out STD_LOGIC;
           scene: out std_logic_vector(1 downto 0);
           update: out std_logic);
end GameLogic;

architecture Behavioral of GameLogic is

type state_type is (INIT, DRAW, WAIT_RENDER, WAIT_FRAME, UPDATES);
signal state: state_type;

begin

prc: process(clk, rst)
begin
if rst='1' then 
    state <= INIT;
    scene <= "00";
    render_start <= '0';
    elsif rising_edge(clk) then
        --clear render_start so it becomes a one-cycle pulse
        render_start <= '0';
        case state is 
            when INIT =>
                state <= DRAW;
            when DRAW =>
                render_start <= '1';
                scene <= mode_scene;
                state <= WAIT_RENDER;
            when WAIT_RENDER =>
                if render_done='1' then
                    state <= WAIT_FRAME;
                end if;
            when WAIT_FRAME=>
                if frame_done='1' then
                    state <= UPDATES;
                end if;
            when UPDATES=>
                state <= DRAW;
        end case;
    end if;
end process;

update <= '1' when state = UPDATES else '0';

end Behavioral;
