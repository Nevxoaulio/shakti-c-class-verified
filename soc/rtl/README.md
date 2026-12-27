# SoC RTL mapping (Phase 2, C-Class fallback)

Core + interconnect + memory + peripherals are the existing BSV-generated
Shakti C-Class SoC under build/hw/verilog (mkSoc/mkTbSoc and supporting modules).
Wrapper boundary: soc/rtl/core_wrapper.sv, soc/rtl/top.sv.
Clock/reset: MakeClock.v, MakeReset0.v, MakeResetA.v, SyncReset*.v in build/hw/verilog.
Memory: BRAM1Load.v, BRAM2BELoad.v, bram_1rw.v, bram_2rw.v.
Interconnect: AXI4_Fabric (generated BSV), peripheral devices under devices/.
Full VEGA ET1031 swap-in replaces core_wrapper only.
