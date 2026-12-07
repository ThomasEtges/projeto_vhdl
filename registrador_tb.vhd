library IEEE;
use IEEE.STD_LOGIC_1164.all;
use IEEE.STD_LOGIC_unsigned.all;

entity tb is
end tb;

architecture tb of tb is	   

    type mem_rom is array (0 to 15) of std_logic_vector(7 downto 0);
    constant ROM1 : mem_rom :=( x"01", x"23", x"34", x"56", x"78", x"AB", x"CD", x"EF", x"11",
                                x"22", x"33", x"44", x"55", x"66", x"77", x"88");
                                	  
    signal ck, reset : std_logic := '0'; 
	
    signal dado, ff, latch : std_logic_vector(7 downto 0);	
	
begin
    
   FF1: entity work.flip_flop port map (clock => ck, reset => reset, entrada => dado, saida_FF => ff );
	
	LATCH1: entity  work.latch port map (clock => ck, reset => reset, entrada => dado, saida_latch => latch);
		
	process	 
        variable i : integer :=0;
    begin
        dado <= ROM1(i);
        if i=15 then i:=0; else  i := i + 1; end if;
        wait for 17 ns;
    end process;
  
    ck <= not ck after 25 ns;	 -- período de 50 ns  
	
    reset <= '0', '1' after 5 ns, '0' after 15 ns;
		
end tb;