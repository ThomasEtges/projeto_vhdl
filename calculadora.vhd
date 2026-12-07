-- Entidade de topo: Unidade de Cálculo MSS. Descrição puramente estrutural.
library IEEE;
use IEEE.STD_LOGIC_1164.all;

entity calculadora is
port(clk, rst, start, data_valid : in  std_logic;
     data_in                     : in  std_logic_vector(7 downto 0);
     result                      : out std_logic_vector(7 downto 0);
     result_valid                : out std_logic;
     addr_out                    : out std_logic_vector(3 downto 0);
     prog_mode, done             : out std_logic
);
end calculadora;

architecture estrutural of calculadora is
    signal we, clr_end, inc_end, ld_rb, start_mss, ld_res, p : std_logic;
    signal endereco                                          : std_logic_vector(3 downto 0);
    signal dout, rb, a, b, r                                 : std_logic_vector(7 downto 0);
begin
    -- desmembramento do byte em nibbles, estendidos com zeros para o MSS de 8 bits
    a <= "0000" & rb(7 downto 4);   -- nibble alto
    b <= "0000" & rb(3 downto 0);   -- nibble baixo

    addr_out <= endereco;

    MEM: entity work.memoria generic map (LARG_DADO => 8, LARG_END => 4)
         port map (clk => clk, reset => rst, we => we, addr => endereco, din => data_in, dout => dout);

    CONT: entity work.contador_end
          port map (clk => clk, reset => rst, clr => clr_end, inc => inc_end, endereco => endereco);

    REG_RB: entity work.reg_dado
            port map (clk => clk, reset => rst, ld => ld_rb, entrada => dout, saida => rb);

    MULT: entity work.mss
          port map (clk => clk, rst => rst, start => start_mss, a => a, b => b, r => r, p => p);

    REG_RES: entity work.reg_dado
             port map (clk => clk, reset => rst, ld => ld_res, entrada => r, saida => result);

    UC: entity work.uc_calc
        port map (clk => clk, rst => rst, start => start, data_valid => data_valid, p => p,
                  endereco => endereco, we => we, clr_end => clr_end, inc_end => inc_end,
                  ld_rb => ld_rb, start_mss => start_mss, ld_res => ld_res,
                  result_valid => result_valid, prog_mode => prog_mode, done => done);
end estrutural;
