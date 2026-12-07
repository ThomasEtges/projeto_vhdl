library IEEE;
use IEEE.STD_LOGIC_1164.all;

entity flip_flop is
port(clock, reset: in  std_logic;
     entrada : in   std_logic_vector(7 downto 0);
	 saida_ff :   out  std_logic_vector(7 downto 0)
);
end flip_flop;   

architecture a1 of flip_flop is	  
begin    
	process (clock, reset, entrada)
	begin
		if reset = '1' then
		    saida_ff <= (others =>'0');                -- portável
		elsif clock'event and clock='1' then          --  só altera a saída na borda do clock
		    saida_ff <=  entrada;
		end if; 
	end process;
end a1;


