-- Parte operativa (BO) do Multiplicador por Somas Sucessivas (Anexo A.2).
-- Registradores AR, BR, ACC; multiplexador MB; somador ACC + AR; subtrator BR - 1;
-- comparadores AR = 0 (CAR) e BR = 0 (CBR).
library IEEE;
use IEEE.STD_LOGIC_1164.all;
use IEEE.STD_LOGIC_unsigned.all;

entity mss_bo is
port(clk, rst                       : in  std_logic;
     a, b                           : in  std_logic_vector(7 downto 0);
     lar, lbr, mb, lacc, resetacc   : in  std_logic;
     car, cbr                       : out std_logic;
     r                              : out std_logic_vector(7 downto 0)
);
end mss_bo;

architecture a1 of mss_bo is
    signal ar, br, acc, saida_mb : std_logic_vector(7 downto 0);
begin
    saida_mb <= b when mb = '0' else br - 1;    -- MB: 0 = carga inicial de B; 1 = BR - 1

    process (clk, rst)
    begin
        if rst = '1' then
            ar  <= (others => '0');
            br  <= (others => '0');
            acc <= (others => '0');
        elsif clk'event and clk = '1' then
            if lar = '1' then
                ar <= a;
            end if;
            if lbr = '1' then
                br <= saida_mb;
            end if;
            if resetacc = '1' then
                acc <= (others => '0');
            elsif lacc = '1' then
                acc <= acc + ar;
            end if;
        end if;
    end process;

    car <= '1' when ar = x"00" else '0';
    cbr <= '1' when br = x"00" else '0';
    r   <= acc;
end a1;
