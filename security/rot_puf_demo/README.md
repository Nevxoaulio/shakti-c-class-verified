# RO-PUF + PMP Hardware Root of Trust Demo (NEX-RV1)

## Flow
1. M-mode: read RO-PUF (128-bit), derive device key, store in PMP-locked region
2. Drop to U-mode
3. U-mode reads key address -> expected mcause=0x5 (load access fault)
4. M-mode handler prints PUF_DERIVED + PMP_VIOLATION_CAUGHT

## Reference
- SPIRS: open-source HW RoT for RISC-V, PMP as Root of Trust for Storage
- DICE layering for compound device identity
