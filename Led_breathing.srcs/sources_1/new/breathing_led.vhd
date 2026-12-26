library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity breathing_led is
    Port ( 
        clk   : in  STD_LOGIC; -- Clock 100 MHz (chân E3)
        rst   : in  STD_LOGIC; -- Nút nh?n Reset (BTN0)
        sw_en : in  STD_LOGIC; -- Công t?c b?t/t?t hi?u ?ng (SW0)
        led   : out STD_LOGIC_VECTOR (3 downto 0) -- 4 LED ??n (LD4 - LD7)
    );
end breathing_led;

architecture Behavioral of breathing_led is
    -- H?ng s? ??m cho 5ms ? 100MHz (500,000 - 1)
    constant STEP_MAX : integer := 499999; 
    
    -- B? ??m t?o xung PWM (16-bit: 8 bit th?p chia t?n, 8 bit cao so sánh PWM)
    signal pwm_cnt    : unsigned(15 downto 0) := (others => '0');
    
    -- B? ??m th?i gian chuy?n m?c sáng (5ms)
    signal step_cnt   : integer range 0 to STEP_MAX := 0;
    
    -- Giá tr? ?? r?ng xung hi?n t?i (0 ??n 255)
    signal duty_cycle : unsigned(7 downto 0) := (others => '0');
    
    -- C? h??ng ??m: '1' = sáng d?n (t?ng), '0' = t?t d?n (gi?m)
    signal dir_up     : STD_LOGIC := '1';
    
    -- Tín hi?u ngõ ra PWM n?i b?
    signal pwm_out    : STD_LOGIC := '0';

begin

    -- 1. Kh?i t?o xung PWM (t?n s? ~1.52 kHz, ?? phân gi?i 8-bit)
    process(clk)
    begin
        if rising_edge(clk) then
            if rst = '1' then
                pwm_cnt <= (others => '0');
            else
                pwm_cnt <= pwm_cnt + 1;
            end if;
        end if;
    end process;

    -- So sánh 8 bit cao c?a pwm_cnt (t? 0..255) v?i duty_cycle
    pwm_out <= '1' when (pwm_cnt(15 downto 8) < duty_cycle) else '0';

    -- 2. Kh?i ?i?u khi?n hi?u ?ng th? (t?ng/gi?m duty_cycle m?i 5ms)
    process(clk)
    begin
        if rising_edge(clk) then
            if rst = '1' then
                step_cnt   <= 0;
                duty_cycle <= (others => '0');
                dir_up     <= '1';
            elsif sw_en = '1' then
                if step_cnt = STEP_MAX then
                    step_cnt <= 0;
                    
                    -- C?p nh?t giá tr? duty_cycle theo h??ng ??m
                    if dir_up = '1' then
                        if duty_cycle = 255 then
                            dir_up <= '0'; -- ??t ??nh sáng -> ??o chi?u t?t d?n
                        else
                            duty_cycle <= duty_cycle + 1;
                        end if;
                    else
                        if duty_cycle = 0 then
                            dir_up <= '1'; -- T?t h?n -> ??o chi?u sáng d?n
                        else
                            duty_cycle <= duty_cycle - 1;
                        end if;
                    end if;
                else
                    step_cnt <= step_cnt + 1;
                end if;
            end if;
        end if;
    end process;

    -- Xu?t tín hi?u PWM ra c? 4 ?èn LED ??n (LD4 - LD7)
    led <= (others => pwm_out) when sw_en = '1' else (others => '0');

end Behavioral;