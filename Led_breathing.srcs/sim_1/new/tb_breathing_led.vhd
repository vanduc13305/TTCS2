library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity tb_breathing_led is
end tb_breathing_led;

architecture Behavioral of tb_breathing_led is
    component breathing_led
        Port ( 
            clk   : in  STD_LOGIC;
            rst   : in  STD_LOGIC;
            sw_en : in  STD_LOGIC;
            led   : out STD_LOGIC_VECTOR (3 downto 0)
        );
    end component;

    signal clk   : STD_LOGIC := '0';
    signal rst   : STD_LOGIC := '0';
    signal sw_en : STD_LOGIC := '0';
    signal led   : STD_LOGIC_VECTOR (3 downto 0);

    constant CLK_PERIOD : time := 10 ns; -- 100 MHz
begin
    uut: breathing_led Port Map (
        clk   => clk,
        rst   => rst,
        sw_en => sw_en,
        led   => led
    );

    -- T?o xung clock 100 MHz
    clk_process : process
    begin
        clk <= '0';
        wait for CLK_PERIOD/2;
        clk <= '1';
        wait for CLK_PERIOD/2;
    end process;

    -- K?ch b?n ki?m th?
    stim_proc: process
    begin
        rst   <= '1';
        sw_en <= '0';
        wait for 100 ns;
        
        rst   <= '0';
        sw_en <= '1'; -- B?t ??u ch?y hi?u ?ng breathing
        wait for 5 ms;
        
        wait;
    end process;
end Behavioral;