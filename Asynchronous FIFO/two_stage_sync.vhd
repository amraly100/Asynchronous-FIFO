--===============================================================================--
--============================= TWO-STAGE SYNCHRONIZER ==========================--
--===============================================================================--
-- @file      : two_stage_sync.vhd
-- @brief     : Cross-domain two-stage synchronizer for Gray-coded pointers
-- @author    : Robir_Tamer
--===============================================================================--

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

--===============================================================================--
--================================== ENTITY =====================================--
--===============================================================================--
entity two_stage_sync is
    generic (
        ADD_WIDTH : integer := 3  -- Address width (used for FIFO pointers)
    );
    port (
        clk    : in  std_logic;                             -- Target domain clock
        rst_n  : in  std_logic;                             -- Active-low reset
        d_in   : in  std_logic_vector(ADD_WIDTH downto 0);  -- Input pointer (from other clock domain)
        q_out  : out std_logic_vector(ADD_WIDTH downto 0)   -- Synchronized output pointer
    );
end two_stage_sync;

--===============================================================================--
--============================= ARCHITECTURE ====================================--
--===============================================================================--
architecture Behavioral of two_stage_sync is

    --======================== Internal Synchronizer Registers ==================--
    signal sync_ff1 : std_logic_vector(ADD_WIDTH downto 0);
    signal sync_ff2 : std_logic_vector(ADD_WIDTH downto 0);

--===============================================================================--
--============================= PROCESS BEGIN ===================================--
--===============================================================================--
begin
    --======================= Synchronization Logic ============================--
    process(clk, rst_n)
    begin
        if rst_n = '0' then
            sync_ff1 <= (others => '0');
            sync_ff2 <= (others => '0');
        elsif rising_edge(clk) then
            sync_ff1 <= d_in;
            sync_ff2 <= sync_ff1;
        end if;
    end process;

    --======================= Output Assignment ================================--
    q_out <= sync_ff2;

end Behavioral;
