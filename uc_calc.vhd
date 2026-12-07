-- Unidade de controle principal da calculadora (FSM com 3 processos:
-- registrador de estado, lógica de próximo estado e lógica de saída).
library IEEE;
use IEEE.STD_LOGIC_1164.all;

entity uc_calc is
port(clk, rst, start, data_valid, p : in  std_logic;
     endereco                       : in  std_logic_vector(3 downto 0);
     we, clr_end, inc_end, ld_rb, start_mss, ld_res,
     result_valid, prog_mode, done  : out std_logic
);
end uc_calc;

architecture a1 of uc_calc is
    type estado_t is (S_IDLE, S_PROG, S_RD_ADDR, S_RD_WAIT, S_LD_RB,
                      S_START_MSS, S_WAIT_MSS, S_OUT, S_NEXT, S_FIM);
    signal estado, prox : estado_t;
begin
    -- registrador de estado
    process (clk, rst)
    begin
        if rst = '1' then
            estado <= S_IDLE;
        elsif clk'event and clk = '1' then
            estado <= prox;
        end if;
    end process;

    -- lógica de próximo estado
    process (estado, start, data_valid, endereco, p)
    begin
        case estado is
            when S_IDLE =>
                if start = '1' then prox <= S_PROG; else prox <= S_IDLE; end if;
            when S_PROG =>                      -- sai após a 16ª gravação (endereço 15)
                if data_valid = '1' and endereco = "1111" then prox <= S_RD_ADDR; else prox <= S_PROG; end if;
            when S_RD_ADDR   => prox <= S_RD_WAIT;
            when S_RD_WAIT   => prox <= S_LD_RB;
            when S_LD_RB     => prox <= S_START_MSS;
            when S_START_MSS => prox <= S_WAIT_MSS;
            when S_WAIT_MSS =>                  -- tempo variável: só avança com p = '1'
                if p = '1' then prox <= S_OUT; else prox <= S_WAIT_MSS; end if;
            when S_OUT       => prox <= S_NEXT;
            when S_NEXT =>
                if endereco = "1111" then prox <= S_FIM; else prox <= S_RD_WAIT; end if;
            when S_FIM =>
                if start = '1' then prox <= S_IDLE; else prox <= S_FIM; end if;
        end case;
    end process;

    -- lógica de saída (todas as saídas com valor padrão: sem latches)
    process (estado, data_valid, endereco, p)
    begin
        we <= '0'; clr_end <= '0'; inc_end <= '0'; ld_rb <= '0'; start_mss <= '0';
        ld_res <= '0'; result_valid <= '0'; prog_mode <= '0'; done <= '0';
        case estado is
            when S_IDLE      => clr_end <= '1';
            when S_PROG      => prog_mode <= '1'; we <= data_valid; inc_end <= data_valid;
            when S_RD_ADDR   => clr_end <= '1';
            when S_RD_WAIT   => null;           -- espera 1 ciclo da leitura síncrona
            when S_LD_RB     => ld_rb <= '1';
            when S_START_MSS => start_mss <= '1';
            when S_WAIT_MSS  => ld_res <= p;    -- captura r junto com p, para result estar válido em S_OUT
            when S_OUT       => result_valid <= '1';
            when S_NEXT =>
                if endereco /= "1111" then inc_end <= '1'; end if;
            when S_FIM       => done <= '1';
        end case;
    end process;
end a1;
