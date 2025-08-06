--===============================================================================--
--==================================DOCUMENTATION================================--
--===============================================================================--
-- @file      : FIFO_TOP.vhd
-- @author    : Robir_Tamer
-- @brief     : Top-level structural integration of Asynchronous FIFO system
--===============================================================================--

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

--===============================================================================--
--====================================ENTITY=====================================--
--===============================================================================--
entity FIFO_TOP is
    generic (
        DATA_WIDTH : integer := 8;  -- Width of each data word
        ADD_WIDTH  : integer := 3;  -- Address width (depth = 2^ADD_WIDTH)
        DEPTH      : integer := 8   -- FIFO depth
    );
    port (
        --================ Clock & Reset =================--
        wr_clk   : in std_logic;
        rd_clk   : in std_logic;
        wrst_n   : in std_logic;
        rrst_n   : in std_logic;

        --================ Control & Data =================--
        wr_en     : in std_logic;
        rd_en     : in std_logic;
        data_in   : in std_logic_vector(DATA_WIDTH - 1 downto 0);
        data_out  : out std_logic_vector(DATA_WIDTH - 1 downto 0);
        full      : out std_logic;
        empty     : out std_logic
    );
end entity;

--===============================================================================--
--=============================ARCHITECTURE BODY=================================--
--===============================================================================--
architecture structural of FIFO_TOP is

    --====================== Component Declarations ========================--
    component FIFO_memory
        generic (
            DATA_WIDTH : integer := 8;
            ADD_WIDTH  : integer := 3;
            DEPTH      : integer := 8
        );
        port (
            wr_clk   : in std_logic;
            wr_en    : in std_logic;
            rd_clk   : in std_logic;
            rd_en    : in std_logic;
            data_in  : in std_logic_vector(DATA_WIDTH - 1 downto 0);
            wr_ptr   : in std_logic_vector(ADD_WIDTH downto 0);
            rd_ptr   : in std_logic_vector(ADD_WIDTH downto 0);
            full     : in std_logic;
            empty    : in std_logic;
            data_out : out std_logic_vector(DATA_WIDTH - 1 downto 0)
        );
    end component;

    component wr_ptr_handle
        generic (
            DATA_WIDTH : integer := 8;
            ADD_WIDTH  : integer := 3;
            DEPTH      : integer := 8
        );
        port (
            wr_clk       : in std_logic;
            wr_en        : in std_logic;
            wrst_n       : in std_logic;
            g_rptr_sync  : in std_logic_vector(ADD_WIDTH downto 0);
            b_wptr       : out std_logic_vector(ADD_WIDTH downto 0);
            g_wptr       : out std_logic_vector(ADD_WIDTH downto 0);
            full         : out std_logic
        );
    end component;

    component rd_ptr_handle
        generic (
            DATA_WIDTH : integer := 8;
            ADD_WIDTH  : integer := 3;
            DEPTH      : integer := 8
        );
        port (
            rd_clk       : in std_logic;
            rd_en        : in std_logic;
            rrst_n       : in std_logic;
            g_wptr_sync  : in std_logic_vector(ADD_WIDTH downto 0);
            b_rptr       : out std_logic_vector(ADD_WIDTH downto 0);
            g_rptr       : out std_logic_vector(ADD_WIDTH downto 0);
            empty        : out std_logic
        );
    end component;

    component two_stage_sync
        generic (ADD_WIDTH : integer := 3);
        port (
            clk    : in std_logic;
            rst_n  : in std_logic;
            d_in   : in std_logic_vector(ADD_WIDTH downto 0);
            q_out  : out std_logic_vector(ADD_WIDTH downto 0)
        );
    end component;

    --====================== Internal Signal Declarations ========================--
    signal b_wptr, b_rptr     : std_logic_vector(ADD_WIDTH downto 0);
    signal g_wptr, g_rptr     : std_logic_vector(ADD_WIDTH downto 0);
    signal g_wptr_sync        : std_logic_vector(ADD_WIDTH downto 0);
    signal g_rptr_sync        : std_logic_vector(ADD_WIDTH downto 0);
    signal full_wire, empty_wire : std_logic;

begin

    --====================== Component Instantiations ========================--

    -- Memory Block
    FIFO_mem : FIFO_memory
        generic map (
            DATA_WIDTH => DATA_WIDTH,
            ADD_WIDTH  => ADD_WIDTH,
            DEPTH      => DEPTH
        )
        port map (
            wr_clk   => wr_clk,
            wr_en    => wr_en,
            rd_clk   => rd_clk,
            rd_en    => rd_en,
            data_in  => data_in,
            wr_ptr   => b_wptr,
            rd_ptr   => b_rptr,
            full     => full_wire,
            empty    => empty_wire,
            data_out => data_out
        );

    -- Write Pointer Handler
    write_pointer_handler : wr_ptr_handle
        generic map (
            DATA_WIDTH => DATA_WIDTH,
            ADD_WIDTH  => ADD_WIDTH,
            DEPTH      => DEPTH
        )
        port map (
            wr_clk       => wr_clk,
            wr_en        => wr_en,
            wrst_n       => wrst_n,
            g_rptr_sync  => g_rptr_sync,
            b_wptr       => b_wptr,
            g_wptr       => g_wptr,
            full         => full_wire
        );

    -- Read Pointer Handler
    read_pointer_handler : rd_ptr_handle
        generic map (
            DATA_WIDTH => DATA_WIDTH,
            ADD_WIDTH  => ADD_WIDTH,
            DEPTH      => DEPTH
        )
        port map (
            rd_clk       => rd_clk,
            rd_en        => rd_en,
            rrst_n       => rrst_n,
            g_wptr_sync  => g_wptr_sync,
            b_rptr       => b_rptr,
            g_rptr       => g_rptr,
            empty        => empty_wire
        );

    -- Write-to-Read Synchronizer
    synchronizer_1 : two_stage_sync
        generic map (ADD_WIDTH => ADD_WIDTH)
        port map (
            clk    => rd_clk,
            rst_n  => rrst_n,
            d_in   => g_wptr,
            q_out  => g_wptr_sync
        );

    -- Read-to-Write Synchronizer
    synchronizer_2 : two_stage_sync
        generic map (ADD_WIDTH => ADD_WIDTH)
        port map (
            clk    => wr_clk,
            rst_n  => wrst_n,
            d_in   => g_rptr,
            q_out  => g_rptr_sync
        );

    --====================== Output Connections ========================--
    full  <= full_wire;
    empty <= empty_wire;

end architecture;

