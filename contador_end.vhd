-- Contador de endereços de 4 bits (0 a 15) com zeramento (clr) e incremento (inc).
library IEEE;
use IEEE.STD_LOGIC_1164.all;
use IEEE.STD_LOGIC_unsigned.all;

entity contador_end is
port(clk, reset, clr, inc : in  std_logic;
     endereco             : out std_logic_vector(3 downto 0)
);
end contador_end;

architecture a1 of contador_end is
    signal cont : std_logic_vector(3 downto 0);
begin
    process (clk, reset)
    begin
        if reset = '1' then
            cont <= (others => '0');
        elsif clk'event and clk = '1' then
            if clr = '1' then
                cont <= (others => '0');
            elsif inc = '1' then
                cont <= cont + 1;
            end if;
        end if;
    end process;

    endereco <= cont;
end a1;
