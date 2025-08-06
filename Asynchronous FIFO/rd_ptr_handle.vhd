--===============================================================================--
--==================================DOCUMENTATION================================--
--===============================================================================--
-- @file      : rd_ptr_handle.vhd
-- @brief     : Read pointer generator for Asynchronous FIFO
-- @author    : Robir_Tamer
--===============================================================================--

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

--===============================================================================--
--====================================ENTITY=====================================--
--===============================================================================--
entity rd_ptr_handle is
    generic (
        DATA_WIDTH : integer := 8;  -- Width of data word
        ADD_WIDTH  : integer := 3;  -- Address width
        DEPTH      : integer := 8   -- FIFO depth
    );
    port (
        --================ Clocks & Reset =================--
        rd_clk       : in  std_logic;
        rd_en        : in  std_logic;
        rrst_n       : in  std_logic;

        --================ Pointer & Status =================--
        g_wptr_sync  : in  std_logic_vector(ADD_WIDTH downto 0); -- Synced write pointer (from write domain)
        b_rptr       : out std_logic_vector(ADD_WIDTH downto 0); -- Binary read pointer (to memory)
        g_rptr       : out std_logic_vector(ADD_WIDTH downto 0); -- Gray-coded read pointer (to sync)
        empty        : out std_logic                              -- FIFO empty flag
    );
end entity;

--===============================================================================--
--=============================ARCHITECTURE BODY=================================--
--===============================================================================--
architecture Behavioral of rd_ptr_handle is

    --================== Internal Registers ==================--
    signal b_rptr_reg  : std_logic_vector(ADD_WIDTH downto 0);  -- Binary read pointer
    signal g_rptr_reg  : std_logic_vector(ADD_WIDTH downto 0);  -- Gray read pointer
    signal empty_reg   : std_logic := '1';                      -- Local empty register

begin

    --================== READ POINTER PROCESS ==================--
    process (rd_clk, rrst_n)
        variable next_b_rptr : std_logic_vector(ADD_WIDTH downto 0);
        variable next_g_rptr : std_logic_vector(ADD_WIDTH downto 0);
    begin
        if rrst_n = '0' then
            b_rptr_reg <= (others => '0');
            g_rptr_reg <= (others => '0');
            empty_reg  <= '1';

        elsif rising_edge(rd_clk) then

            --================== Normal Read ==================--
            if rd_en = '1' and empty_reg = '0' then
                next_b_rptr := std_logic_vector(unsigned(b_rptr_reg) + 1);
                next_g_rptr := std_logic_vector(unsigned(next_b_rptr) xor (unsigned(next_b_rptr) srl 1));

                b_rptr_reg <= next_b_rptr;
                g_rptr_reg <= next_g_rptr;

                -- Check if FIFO will be empty after read
                if next_g_rptr = g_wptr_sync then
                    empty_reg <= '1';
                else
                    empty_reg <= '0';
                end if;

            --================== No Read: Update Empty ==================--
            else
                if g_rptr_reg = g_wptr_sync then
                    empty_reg <= '1';
                else
                    empty_reg <= '0';
                end if;
            end if;
        end if;
    end process;

    --================== OUTPUT ASSIGNMENTS ==================--
    empty  <= empty_reg;
    b_rptr <= b_rptr_reg;
    g_rptr <= g_rptr_reg;

end architecture;
