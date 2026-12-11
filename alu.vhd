library ieee;
use ieee.std_logic_1164.all;
use ieee.std_logic_unsigned.all;
use work.alulib.all;

entity alu is
    generic (n : integer := 8);
    port (
        ac   : in  std_logic_vector(n-1 downto 0);
        db   : in  std_logic_vector(n-1 downto 0);
        alus : in  std_logic_vector(7 downto 1);
        dout : out std_logic_vector(n-1 downto 0)
    );
end alu;

architecture arch of alu is
    signal zeros      : std_logic_vector(7 downto 0);
    signal db_not     : std_logic_vector(7 downto 0);
    signal mux_ac_out : std_logic_vector(7 downto 0);
    signal mux_db_out : std_logic_vector(7 downto 0);
    signal arith_out  : std_logic_vector(7 downto 0);
    signal logic_out  : std_logic_vector(7 downto 0);
    signal l_and      : std_logic_vector(7 downto 0);
    signal l_or       : std_logic_vector(7 downto 0);
    signal l_xor      : std_logic_vector(7 downto 0);
    signal l_not      : std_logic_vector(7 downto 0);
    signal sel_arith  : std_logic_vector(1 downto 0);
    signal sel_logic  : std_logic_vector(1 downto 0);
    signal c_out      : std_logic;
begin
    zeros     <= (others => '0');
    db_not    <= not db;
    sel_arith <= alus(2) & alus(3);
    sel_logic <= alus(5) & alus(6);

    -- Λογικές πράξεις
    l_and <= ac and db;
    l_or  <= ac or db;
    l_xor <= ac xor db;
    l_not <= not ac;

    -- Arithmetic Unit
    u_mux_ac : mux2
        port map (
            d0 => zeros,
            d1 => ac,
            s  => alus(1),
            y  => mux_ac_out
        );

    u_mux_db : mux4
        port map (
            d0 => zeros,
            d1 => db,
            d2 => db_not,
            d3 => zeros,
            s  => sel_arith,
            y  => mux_db_out
        );

    u_adder : adder8bit
        port map (
            a    => mux_ac_out,
            b    => mux_db_out,
            cin  => alus(4),
            s    => arith_out,
            cout => c_out
        );

    -- Logic Unit
    u_mux_logic : mux4
        port map (
            d0 => l_and,
            d1 => l_or,
            d2 => l_xor,
            d3 => l_not,
            s  => sel_logic,
            y  => logic_out
        );

    -- Τελικός πολυπλέκτης (Arithmetic vs Logic)
    u_mux_out : mux2
        port map (
            d0 => arith_out,
            d1 => logic_out,
            s  => alus(7),
            y  => dout
        );
end arch;