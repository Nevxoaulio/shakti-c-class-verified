module ai_accel_top (
  input  logic clk,
  input  logic rst_n,
  input  logic        csr_valid,
  input  logic        csr_write,
  input  logic [7:0]  csr_addr,
  input  logic [31:0] csr_wdata,
  output logic [31:0] csr_rdata,
  output logic        csr_ready,
  output logic        mem_req,
  output logic        mem_we,
  output logic [31:0] mem_addr,
  output logic [31:0] mem_wdata,
  input  logic [31:0] mem_rdata,
  input  logic        mem_ready,
  output logic        irq
);
  localparam int GROUPS = 8;
  localparam int LANES  = 8;
  localparam int NIN    = 8;
  localparam int NHID   = 8;
  localparam int NOUT   = 1;

  logic [31:0] ctrl, status, cfg_mode, cfg_layers;
  logic [31:0] weight_base, input_base, output_base;
  logic [31:0] weight_len, input_len, output_len;
  logic [31:0] mac_count, cycle_count, perf_gops;

  logic signed [15:0] w1 [0:63];
  logic signed [15:0] b1 [0:7];
  logic signed [15:0] w2 [0:7];
  logic signed [15:0] b2;
  logic signed [15:0] in_q [0:7];
  logic signed [15:0] hid_q [0:7];
  logic signed [15:0] out_q;

  typedef enum logic [3:0] {
    S_IDLE, S_LOAD_W1, S_LOAD_B1, S_LOAD_IN, S_COMP1,
    S_LOAD_W2, S_LOAD_B2, S_COMP2, S_STORE, S_DONE
  } state_t;
  state_t state;
  logic [7:0] idx;
  logic [31:0] cycles;
  logic [15:0] macs_done;

  logic signed [15:0] a_flat [0:63];
  logic signed [15:0] b_flat [0:63];
  logic signed [39:0] dot [0:7];
  logic signed [39:0] acc [0:7];
  logic mac_clear, mac_en;

  mac_array #(.GROUPS(GROUPS), .LANES(LANES)) u_mac (
    .clk(clk), .rst_n(rst_n), .clear(mac_clear), .en(mac_en),
    .a_flat(a_flat), .b_flat(b_flat), .dot(dot), .acc(acc)
  );

  always_comb begin
    for (int g = 0; g < GROUPS; g++) begin
      for (int l = 0; l < LANES; l++) begin
        if (state == S_COMP1) begin
          a_flat[g*LANES+l] = in_q[l];
          b_flat[g*LANES+l] = w1[g*LANES+l];
        end else if (state == S_COMP2) begin
          a_flat[g*LANES+l] = (g == 0) ? hid_q[l] : 16'sd0;
          b_flat[g*LANES+l] = (g == 0) ? w2[l] : 16'sd0;
        end else begin
          a_flat[g*LANES+l] = 16'sd0;
          b_flat[g*LANES+l] = 16'sd0;
        end
      end
    end
  end

  function automatic logic signed [15:0] sat16(input logic signed [39:0] x);
    if (x > 40'sd32767) sat16 = 16'sd32767;
    else if (x < -40'sd32768) sat16 = -16'sd32768;
    else sat16 = x[15:0];
  endfunction

  logic signed [15:0] t2_sat;
  logic signed [15:0] lut_val;
  always_comb begin
    t2_sat = sat16(dot[0] + b2);
  end
  activation_lut u_lut (.x(t2_sat), .val(lut_val));

  always_comb begin
    csr_ready = 1'b1;
    csr_rdata = 32'h0;
    case (csr_addr)
      8'h00: csr_rdata = ctrl;
      8'h04: csr_rdata = status;
      8'h08: csr_rdata = cfg_mode;
      8'h0C: csr_rdata = cfg_layers;
      8'h10: csr_rdata = weight_base;
      8'h14: csr_rdata = input_base;
      8'h18: csr_rdata = output_base;
      8'h1C: csr_rdata = weight_len;
      8'h20: csr_rdata = input_len;
      8'h24: csr_rdata = output_len;
      8'h28: csr_rdata = mac_count;
      8'h2C: csr_rdata = cycle_count;
      8'h30: csr_rdata = perf_gops;
      default: csr_rdata = 32'h0;
    endcase
  end

  always_comb begin
    mem_req = 1'b0;
    mem_we = 1'b0;
    mem_addr = 32'h0;
    mem_wdata = 32'h0;
    case (state)
      S_LOAD_W1: begin mem_req = 1'b1; mem_addr = weight_base + (idx * 4); end
      S_LOAD_B1: begin mem_req = 1'b1; mem_addr = weight_base + ((64 + idx) * 4); end
      S_LOAD_IN: begin mem_req = 1'b1; mem_addr = input_base + (idx * 4); end
      S_LOAD_W2: begin mem_req = 1'b1; mem_addr = weight_base + ((72 + idx) * 4); end
      S_LOAD_B2: begin mem_req = 1'b1; mem_addr = weight_base + (80 * 4); end
      S_STORE: begin mem_req = 1'b1; mem_we = 1'b1; mem_addr = output_base; mem_wdata = {16'h0, out_q}; end
      default: ;
    endcase
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      state <= S_IDLE; idx <= 0; cycles <= 0; macs_done <= 0;
      ctrl <= 0; status <= 0; cfg_mode <= 0; cfg_layers <= 0;
      weight_base <= 0; input_base <= 0; output_base <= 0;
      weight_len <= 0; input_len <= 0; output_len <= 0;
      mac_count <= 0; cycle_count <= 0; perf_gops <= 0;
      irq <= 0; out_q <= 0; b2 <= 0;
      mac_clear <= 0; mac_en <= 0;
    end else begin
      if (csr_valid && csr_write) begin
        case (csr_addr)
          8'h00: ctrl <= csr_wdata;
          8'h08: cfg_mode <= csr_wdata;
          8'h0C: cfg_layers <= csr_wdata;
          8'h10: weight_base <= csr_wdata;
          8'h14: input_base <= csr_wdata;
          8'h18: output_base <= csr_wdata;
          8'h1C: weight_len <= csr_wdata;
          8'h20: input_len <= csr_wdata;
          8'h24: output_len <= csr_wdata;
          default: ;
        endcase
      end

      mac_clear <= 0;
      mac_en <= 0;

      case (state)
        S_IDLE: begin
          irq <= 0;
          status[0] <= 0;
          if (ctrl[0]) begin
            ctrl[0] <= 0;
            status[0] <= 1;
            status[1] <= 0;
            status[2] <= 0;
            cycles <= 0;
            macs_done <= 0;
            idx <= 0;
            state <= S_LOAD_W1;
          end
        end
        S_LOAD_W1: begin
          if (mem_ready) begin
            w1[idx] <= $signed(mem_rdata[15:0]);
            if (idx == 63) begin idx <= 0; state <= S_LOAD_B1; end
            else idx <= idx + 1;
          end
        end
        S_LOAD_B1: begin
          if (mem_ready) begin
            b1[idx] <= $signed(mem_rdata[15:0]);
            if (idx == 7) begin idx <= 0; state <= S_LOAD_IN; end
            else idx <= idx + 1;
          end
        end
        S_LOAD_IN: begin
          if (mem_ready) begin
            in_q[idx] <= $signed(mem_rdata[15:0]);
            if (idx == 7) begin idx <= 0; state <= S_COMP1; end
            else idx <= idx + 1;
          end
        end
        S_COMP1: begin
          for (int g = 0; g < NHID; g++) begin
            logic signed [39:0] t;
            t = dot[g] + $signed(b1[g]);
            hid_q[g] <= (t > 0) ? sat16(t) : 16'sd0;
          end
          macs_done <= macs_done + 64;
          idx <= 0;
          state <= S_LOAD_W2;
        end
        S_LOAD_W2: begin
          if (mem_ready) begin
            w2[idx] <= $signed(mem_rdata[15:0]);
            if (idx == 7) begin idx <= 0; state <= S_LOAD_B2; end
            else idx <= idx + 1;
          end
        end
        S_LOAD_B2: begin
          if (mem_ready) begin
            b2 <= $signed(mem_rdata[15:0]);
            state <= S_COMP2;
          end
        end
        S_COMP2: begin
          out_q <= lut_val;
          macs_done <= macs_done + 8;
          state <= S_STORE;
        end
        S_STORE: begin
          if (mem_ready) begin
            state <= S_DONE;
          end
        end
        S_DONE: begin
          status[0] <= 0;
          status[1] <= 1;
          mac_count <= macs_done;
          cycle_count <= cycles;
          perf_gops <= 0;
          irq <= 1;
          state <= S_IDLE;
        end
        default: state <= S_IDLE;
      endcase
      if (state != S_IDLE && state != S_DONE) cycles <= cycles + 1;
    end
  end
endmodule
