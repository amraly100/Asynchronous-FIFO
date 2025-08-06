--===============================================================================--
--========================= TESTBENCH FOR FIFO_TOP MODULE =======================--
--===============================================================================--
-- @file      : FIFO_TOP_TB.vhd
-- @brief     : Testbench for the full asynchronous FIFO system (top-level wrapper)
-- @author    : Robir_Tamer
--===============================================================================--

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

--===============================================================================--
--====================================ENTITY=====================================--
--===============================================================================--
entity FIFO_TOP_TB is
end FIFO_TOP_TB;

--===============================================================================--
--===========================ARCHITECTURE BEGIN==================================--
--===============================================================================--
architecture Behavioral of FIFO_TOP_TB is

    --========================= Component Declaration ===========================--
    component FIFO_TOP
        generic (
            DATA_WIDTH : integer := 8;
            ADD_WIDTH  : integer := 3;
            DEPTH      : integer := 8
        );
        port (
            wr_clk    : in  std_logic;
            rd_clk    : in  std_logic;
            wr_en     : in  std_logic;
            rd_en     : in  std_logic;
            wrst_n    : in  std_logic;
            rrst_n    : in  std_logic;
            data_in   : in  std_logic_vector(DATA_WIDTH - 1 downto 0);
            data_out  : out std_logic_vector(DATA_WIDTH - 1 downto 0);
            empty     : out std_logic;
            full      : out std_logic
        );
    end component;

    --========================= Constants & Parameters ==========================--
    constant DATA_WIDTH     : integer := 8;
    constant ADD_WIDTH      : integer := 3;
    constant DEPTH          : integer := 8;
    constant WR_CLK_PERIOD  : time := 10 ns;
    constant RD_CLK_PERIOD  : time := 20 ns;

    --========================= Internal Signals ===============================--
    signal wr_clk    : std_logic := '0';
    signal rd_clk    : std_logic := '0';
    signal wr_en     : std_logic := '0';
    signal rd_en     : std_logic := '0';
    signal wrst_n    : std_logic := '0';
    signal rrst_n    : std_logic := '0';
    signal data_in   : std_logic_vector(DATA_WIDTH - 1 downto 0) := (others => '0');
    signal data_out  : std_logic_vector(DATA_WIDTH - 1 downto 0);
    signal empty     : std_logic;
    signal full      : std_logic;
    signal sim_done  : boolean := false;

--===============================================================================--
--========================= DUT INSTANTIATION ===================================--
--===============================================================================--
begin

    DUT: FIFO_TOP
        generic map (
            DATA_WIDTH => DATA_WIDTH,
            ADD_WIDTH  => ADD_WIDTH,
            DEPTH      => DEPTH
        )
        port map (
            wr_clk    => wr_clk,
            rd_clk    => rd_clk,
            wr_en     => wr_en,
            rd_en     => rd_en,
            wrst_n    => wrst_n,
            rrst_n    => rrst_n,
            data_in   => data_in,
            data_out  => data_out,
            empty     => empty,
            full      => full
        );

    --======================== WRITE CLOCK PROCESS ==============================--
    wr_clk_proc : process
    begin
        while not sim_done loop
            wr_clk <= '0';
            wait for WR_CLK_PERIOD / 2;
            wr_clk <= '1';
            wait for WR_CLK_PERIOD / 2;
        end loop;
        wait;
    end process;

    --======================== READ CLOCK PROCESS ===============================--
    rd_clk_proc : process
    begin
        while not sim_done loop
            rd_clk <= '0';
            wait for RD_CLK_PERIOD / 2;
            rd_clk <= '1';
            wait for RD_CLK_PERIOD / 2;
        end loop;
        wait;
    end process;

    --======================== TEST SCENARIOS ===================================--
    stimulus : process
    begin
        --======== Test 0: Reset FIFO =========--
        wrst_n <= '0';
        rrst_n <= '0';
        wait for 200 ns;

        wrst_n <= '1';
        rrst_n <= '1';
        wait for 200 ns;

        --======== Test 1: Fill FIFO and observe FULL flag ========--
        report "TEST 1: Writing full FIFO";
        wr_en <= '1';
        for i in 0 to DEPTH - 1 loop
            data_in <= std_logic_vector(to_unsigned(i + 16, DATA_WIDTH));
            wait until rising_edge(wr_clk);
        end loop;
        wr_en <= '0';
        wait for 200 ns;

        --======== Test 2: Read all data and observe EMPTY flag ========--
        report "TEST 2: Reading full FIFO";
        rd_en <= '1';
        for i in 0 to DEPTH - 1 loop
            wait for RD_CLK_PERIOD * 2;  -- Slow read
        end loop;
        rd_en <= '0';
        wait for 200 ns;

        --======== End Simulation ========--
        wait for 500 ns;
        sim_done <= true;
        wait;
    end process;

end Behavioral;
