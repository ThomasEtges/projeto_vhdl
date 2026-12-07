-- Memória RAM síncrona 16 x 8 bits: escrita e leitura na borda de subida do clock.
-- Leitura registrada: dout só fica válido um ciclo após o endereço ser apresentado.
library IEEE;
use IEEE.STD_LOGIC_1164.all;
use IEEE.STD_LOGIC_unsigned.all;

entity memoria is
generic(LARG_DADO : integer := 8;
        LARG_END  : integer := 4);
port(clk, reset, we : in  std_logic;
     addr           : in  std_logic_vector(LARG_END-1 downto 0);
     din            : in  std_logic_vector(LARG_DADO-1 downto 0);
     dout           : out std_logic_vector(LARG_DADO-1 downto 0)
);
end memoria;

architecture a1 of memoria is
    type ram_t is array (0 to 2**LARG_END - 1) of std_logic_vector(LARG_DADO-1 downto 0);
    signal ram : ram_t := (others => (others => '0'));
begin
    process (clk, reset)
    begin
        if reset = '1' then
            dout <= (others => '0');           -- reset zera só a saída; o conteúdo da RAM é mantido
        elsif clk'event and clk = '1' then
            if we = '1' then
                ram(conv_integer(addr)) <= din;
            end if;
            dout <= ram(conv_integer(addr));
        end if;
    end process;
end a1;
