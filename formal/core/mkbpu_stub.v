module mkbpu(CLK, RST_N,
    mav_prediction_response_r, EN_mav_prediction_response,
    mav_prediction_response, RDY_mav_prediction_response,
    ma_train_bpu_td, EN_ma_train_bpu, RDY_ma_train_bpu,
    ma_mispredict_g, EN_ma_mispredict, RDY_ma_mispredict,
    ma_bpu_enable_e, EN_ma_bpu_enable, RDY_ma_bpu_enable,
    ma_invalidate_btb_index, EN_ma_invalidate_btb, RDY_ma_invalidate_btb);
  parameter [63:0] hartid = 64'd0;
  input CLK, RST_N;
  input [65:0] mav_prediction_response_r;
  input EN_mav_prediction_response;
  output [81:0] mav_prediction_response;
  output RDY_mav_prediction_response;
  input [141:0] ma_train_bpu_td;
  input EN_ma_train_bpu;
  output RDY_ma_train_bpu;
  input [8:0] ma_mispredict_g;
  input EN_ma_mispredict;
  output RDY_ma_mispredict;
  input ma_bpu_enable_e;
  input EN_ma_bpu_enable;
  output RDY_ma_bpu_enable;
  input [4:0] ma_invalidate_btb_index;
  input EN_ma_invalidate_btb;
  output RDY_ma_invalidate_btb;

  assign mav_prediction_response = 82'd0;
  assign RDY_mav_prediction_response = 1'b1;
  assign RDY_ma_train_bpu = 1'b1;
  assign RDY_ma_mispredict = 1'b1;
  assign RDY_ma_bpu_enable = 1'b1;
  assign RDY_ma_invalidate_btb = 1'b1;
endmodule
