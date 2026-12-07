-- Testbench da calculadora: programa as 16 posições (com ciclos de data_valid = '0'
-- intercalados) e confere cada resultado com o produto dos nibbles.
library IEEE;
use IEEE.STD_LOGIC_1164.all;
use IEEE.STD_LOGIC_unsigned.all;

entity tb_calculadora is
end tb_calculadora;

architecture tb of tb_calculadora is

    type mem_rom is array (0 to 15) of std_logic_vector(7 downto 0);
    -- 6 primeiros: exemplos da tabela 4.3 do enunciado
    constant ROM1 : mem_rom := ( x"34", x"A5", x"07", x"20", x"11", x"FF", x"00", x"F0",
                                 x"0F", x"1F", x"F1", x"23", x"96", x"5C", x"E2", x"88");

    signal ck, rst, start, data_valid           : std_logic := '0';
    signal result_valid, prog_mode, done        : std_logic;
    signal data_in, result                      : std_logic_vector(7 downto 0) := (others => '0');
    signal addr_out                             : std_logic_vector(3 downto 0);
    signal fim                                  : std_logic := '0';
    signal n_resultados                         : integer := 0;

begin

    DUT: entity work.calculadora port map (clk => ck, rst => rst, start => start, data_valid => data_valid,
                                           data_in => data_in, result => result, result_valid => result_valid,
                                           addr_out => addr_out, prog_mode => prog_mode, done => done);

    ck <= not ck after 25 ns when fim = '0' else '0';   -- período de 50 ns; para ao final

    -- estímulos: mudam na borda de descida, longe da borda de subida
    estimulos: process
    begin
        rst <= '1';
        wait for 60 ns;
        rst <= '0';
        wait until ck'event and ck = '0';
        assert prog_mode = '0' and done = '0' report "estado inicial errado" severity error;

        start <= '1';
        wait until ck'event and ck = '0';
        start <= '0';
        assert prog_mode = '1' report "prog_mode deveria ser 1" severity error;

        for i in 0 to 15 loop
            data_in    <= ROM1(i);
            data_valid <= '1';
            wait until ck'event and ck = '0';
            data_in    <= x"EE";                -- lixo com data_valid = '0': não pode ser gravado
            data_valid <= '0';
            wait until ck'event and ck = '0';
        end loop;
        assert prog_mode = '0' report "prog_mode deveria voltar a 0" severity error;

        wait until done = '1' for 20 us;
        assert done = '1' report "done nao chegou a 1 (sistema travado?)" severity failure;
        wait until ck'event and ck = '0';
        assert n_resultados = 16 report "esperados 16 resultados, vieram " & integer'image(n_resultados) severity error;
        report "fim da simulacao";
        fim <= '1';
        wait;
    end process;

    -- verificação: a cada result_valid confere endereço e produto
    verifica: process (ck)
        variable dado, esperado : integer;
    begin
        if ck'event and ck = '1' and result_valid = '1' then
            dado     := conv_integer(addr_out);
            esperado := conv_integer(ROM1(dado)(7 downto 4)) * conv_integer(ROM1(dado)(3 downto 0));
            assert dado = n_resultados report "endereco fora de ordem" severity error;
            assert conv_integer(result) = esperado
                report "end " & integer'image(dado) & ": esperado " & integer'image(esperado)
                       & ", obtido " & integer'image(conv_integer(result)) severity error;
            report "end " & integer'image(dado) & ": " & integer'image(conv_integer(result));
            n_resultados <= n_resultados + 1;
        end if;
    end process;

end tb;
