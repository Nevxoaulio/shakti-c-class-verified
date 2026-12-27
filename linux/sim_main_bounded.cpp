#include <verilated.h>
#include <cstdio>
#include <cstdlib>
#include "VmkTbSoc.h"

vluint64_t main_time = 0;
double sc_time_stamp() { return main_time; }

int main(int argc, char** argv) {
    Verilated::commandArgs(argc, argv);
    Verilated::debug(0);
    Verilated::randReset(2);
    VmkTbSoc* top = new VmkTbSoc;
    top->RST_N = 0;
    top->CLK = 0;
    vluint64_t MAX_T = 2000000;
    if (argc > 1) MAX_T = strtoull(argv[1], nullptr, 0);
    while (!Verilated::gotFinish() && main_time < MAX_T) {
        main_time++;
        if ((main_time % 10) == 5) top->CLK = 1;
        if ((main_time % 10) == 0) top->CLK = 0;
        if (main_time > 1 && main_time < 107) top->RST_N = 0;
        else top->RST_N = 1;
        top->eval();
    }
    top->final();
    delete top;
    return 0;
}
