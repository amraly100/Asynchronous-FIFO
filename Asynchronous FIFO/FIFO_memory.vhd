--===============================================================================--
--==================================DOCUMENTATION================================--
--===============================================================================--
-- @file      : FIFO_memory.vhd
-- @author    : Robir_Tamer
-- @brief     : Dual-port memory block for asynchronous FIFO
--===============================================================================--

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

--===============================================================================--
--====================================ENTITY=====================================--
--===============================================================================--
entity FIFO_memory is
    generic (
        DATA_WIDTH : integer := 8;   -- Width of data
        ADD_WIDTH  : integer := 3;   -- Width of address (depth = 2^ADD_WIDTH)
        DEPTH      : integer := 8    -- FIFO depth
    );
    port (
        --================ Write Interface ================--
        wr_clk   : in  std_logic;
        wr_en    : in  std_logic;
        data_in  : in  std_logic_vector(DATA_WIDTH - 1 downto 0);
        wr_ptr   : in  std_logic_vector(ADD_WIDTH downto 0);
        full     : in  std_logic;

        --================ Read Interface =================--
        rd_clk   : in  std_logic;
        rd_en    : in  std_logic;
        rd_ptr   : in  std_logic_vector(ADD_WIDTH downto 0);
        empty    : in  std_logic;
        data_out : out std_logic_vector(DATA_WIDTH - 1 downto 0) := (others => '0')
    );
end entity FIFO_memory;

--===============================================================================--
--=============================ARCHITECTURE BODY=================================--
--===============================================================================--
architecture Behavioral of FIFO_memory is

    -- Memory declaration (dual-port RAM)
    type memory_type is array (0 to DEPTH - 1) of std_logic_vector(DATA_WIDTH - 1 downto 0);
    signal mem : memory_type := (others => (others => '0'));

begin

    --============================================================================--
    --==============================WRITE PROCESS==================================--
    --============================================================================--
    process (wr_clk)
    begin
        if rising_edge(wr_clk) then
            if wr_en = '1' and full = '0' then
                mem(to_integer(unsigned(wr_ptr(ADD_WIDTH - 1 downto 0)))) <= data_in;
            end if;
        end if;
    end process;

    --============================================================================--
    --==============================READ PROCESS===================================--
    --============================================================================--
    process (rd_clk)
    begin
        if rising_edge(rd_clk) then
            if rd_en = '1' and empty = '0' then
                data_out <= mem(to_integer(unsigned(rd_ptr(ADD_WIDTH - 1 downto 0))));
            end if;
        end if;
    end process;

end architecture Behavioral;
