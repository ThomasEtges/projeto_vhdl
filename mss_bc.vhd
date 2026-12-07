-- Parte de controle (BC) do Multiplicador por Somas Sucessivas (Anexo A.3).
-- Estados Idle, S1, done. LAR, LBR, MB, LACC e Resetacc seguem a tabela de transições (Mealy).
-- P é Moore: vale '1' no estado done (multiplicação concluída), como no ASM.
library IEEE;
use IEEE.STD_LOGIC_1164.all;

entity mss_bc is
port(clk, rst, start, car, cbr          : in  std_logic;
     lar, lbr, mb, lacc, resetacc, p    : out std_logic
);
end mss_bc;

architecture a1 of mss_bc is
    type estado_t is (Idle, S1, done);
    signal estado, prox : estado_t;
begin
    -- registrador de estado
    process (clk, rst)
    begin
        if rst = '1' then
            estado <= Idle;
        elsif clk'event and clk = '1' then
            estado <= prox;
        end if;
    end process;

    -- lógica de próximo estado
    process (estado, start, car, cbr)
    begin
        case estado is
            when Idle =>
                if start = '1' then prox <= S1; else prox <= Idle; end if;
            when S1 =>
                if car = '1' or cbr = '1' then prox <= done; else prox <= S1; end if;
            when done =>
                prox <= Idle;
        end case;
    end process;

    -- lógica de saída (valores padrão evitam latches)
    process (estado, start, car, cbr)
    begin
        lar <= '0'; lbr <= '0'; mb <= '0'; lacc <= '0'; resetacc <= '0'; p <= '0';
        case estado is
            when Idle =>
                if start = '1' then             -- AR <- A, BR <- B, ACC <- 0
                    lar <= '1'; lbr <= '1'; resetacc <= '1';
                end if;
            when S1 =>
                mb <= '1';
                if car = '0' and cbr = '0' then -- ACC <- ACC + AR, BR <- BR - 1
                    lbr <= '1'; lacc <= '1';
                end if;
            when done =>
                p <= '1';
        end case;
    end process;
end a1;
