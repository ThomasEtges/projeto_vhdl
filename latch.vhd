library IEEE;
use IEEE.STD_LOGIC_1164.all;

entity latch is
port(clock, reset: in std_logic;
     entrada : in std_logic_vector(7 downto 0);
	 saida_latch : out  std_logic_vector(7 downto 0)
);
end latch;   

architecture a1 of latch is	  
begin    
	process (clock, reset, entrada)
	begin
		if reset = '1' then
           saida_latch <= (others =>'0'); 
		elsif clock='1' then
           saida_latch <=  entrada;
		end if; 
	end process;
end a1;

