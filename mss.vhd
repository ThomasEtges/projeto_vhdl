-- Multiplicador por Somas Sucessivas: liga a parte operativa (BO) à parte de controle (BC).
library IEEE;
use IEEE.STD_LOGIC_1164.all;

entity mss is
port(clk, rst, start : in  std_logic;
     a, b            : in  std_logic_vector(7 downto 0);
     r               : out std_logic_vector(7 downto 0);
     p               : out std_logic
);
end mss;

architecture estrutural of mss is
    signal lar, lbr, mb, lacc, resetacc, car, cbr : std_logic;
begin
    BO: entity work.mss_bo port map (clk => clk, rst => rst, a => a, b => b,
                                     lar => lar, lbr => lbr, mb => mb, lacc => lacc, resetacc => resetacc,
                                     car => car, cbr => cbr, r => r);

    BC: entity work.mss_bc port map (clk => clk, rst => rst, start => start, car => car, cbr => cbr,
                                     lar => lar, lbr => lbr, mb => mb, lacc => lacc, resetacc => resetacc,
                                     p => p);
end estrutural;
