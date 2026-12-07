-- Registrador de 8 bits com carga (ld). Usado como RB (byte lido da memória)
-- e como registrador de saída do resultado.
library IEEE;
use IEEE.STD_LOGIC_1164.all;

entity reg_dado is
port(clk, reset, ld : in  std_logic;
     entrada        : in  std_logic_vector(7 downto 0);
     saida          : out std_logic_vector(7 downto 0)
);
end reg_dado;

architecture a1 of reg_dado is
begin
    process (clk, reset)
    begin
        if reset = '1' then
            saida <= (others => '0');
        elsif clk'event and clk = '1' then
            if ld = '1' then
                saida <= entrada;
            end if;
        end if;
    end process;
end a1;
