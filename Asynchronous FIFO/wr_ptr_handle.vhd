--===============================================================================--
--========================== WRITE POINTER HANDLER ==============================--
--===============================================================================--
-- @file      : wr_ptr_handle.vhd
-- @brief     : Handles binary & Gray-coded write pointers and full condition
-- @author    : Robir_Tamer
--===============================================================================--

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

--===============================================================================--
--================================== ENTITY =====================================--
--===============================================================================--
entity wr_ptr_handle is
    generic (
        DATA_WIDTH : integer := 8;
        ADD_WIDTH  : integer := 3;
        DEPTH      : integer := 8
    );
    port (
        wr_clk       : in  std_logic;                                    -- Write domain clock
        wr_en        : in  std_logic;                                    -- Write enable
        wrst_n       : in  std_logic;                                    -- Active-low write reset
        g_rptr_sync  : in  std_logic_vector(ADD_WIDTH downto 0);         -- Synced Gray read pointer from read domain
        b_wptr       : out std_logic_vector(ADD_WIDTH downto 0);         -- Binary write pointer (to FIFO mem)
        g_wptr       : out std_logic_vector(ADD_WIDTH downto 0);         -- Gray-coded write pointer (to synchronizer)
        full         : out std_logic                                     -- FIFO full flag
    );
end wr_ptr_handle;

--===============================================================================--
--============================= ARCHITECTURE ====================================--
--===============================================================================--
architecture Behavioral of wr_ptr_handle is

    --===================== Internal Registers ============================--
    signal b_wptr_reg     : std_logic_vector(ADD_WIDTH downto 0);  -- Binary write pointer
    signal g_wptr_reg     : std_logic_vector(ADD_WIDTH downto 0);  -- Gray-coded write pointer
    signal full_reg       : std_logic := '0';                      -- Current full flag
    signal next_full_reg  : std_logic := '0';                      -- Next full flag prediction

--===============================================================================--
--============================= MAIN PROCESS ====================================--
--===============================================================================--
begin
    process (wr_clk, wrst_n)
        variable next_b_wptr : std_logic_vector(ADD_WIDTH downto 0);
        variable next_g_wptr : std_logic_vector(ADD_WIDTH downto 0);
        variable full_check  : std_logic_vector(ADD_WIDTH downto 0);
    begin
        if wrst_n = '0' then
            -- Async reset
            b_wptr_reg     <= (others => '0');
            g_wptr_reg     <= (others => '0');
            full_reg       <= '0';
            next_full_reg  <= '0';

        elsif rising_edge(wr_clk) then
            -- Create full_check pattern (inverted MSB-1 for Gray pointer comparison)
            full_check := g_rptr_sync(ADD_WIDTH) & 
                          not g_rptr_sync(ADD_WIDTH-1) & 
                          g_rptr_sync(ADD_WIDTH-2 downto 0);

            if wr_en = '1' then
                -- Increment binary pointer
                next_b_wptr := std_logic_vector(unsigned(b_wptr_reg) + 1);
                -- Convert to Gray
                next_g_wptr := std_logic_vector(unsigned(next_b_wptr) xor (unsigned(next_b_wptr) srl 1));

                -- Store next values
                b_wptr_reg <= next_b_wptr;
                g_wptr_reg <= next_g_wptr;

                -- Predict full
                if next_g_wptr = full_check then
                    next_full_reg <= '1';
                else
                    next_full_reg <= '0';
                end if;
            end if;

            -- Update current full flag
            full_reg <= next_full_reg;
        end if;
    end process;

--===============================================================================--
--============================== OUTPUT MAPPING ================================--
--===============================================================================--
    full   <= full_reg;
    b_wptr <= b_wptr_reg;
    g_wptr <= g_wptr_reg;

end Behavioral;
