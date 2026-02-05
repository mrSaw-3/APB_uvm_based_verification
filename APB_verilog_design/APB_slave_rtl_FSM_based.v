module fifo #(
  parameter addrWidth = 8,
  parameter dataWidth = 8
)(
  input  logic                   pclk,
  input  logic                   rst_n,
  input  logic [addrWidth-1:0]   paddr,
  input  logic                   pwrite,
  input  logic                   psel,
  input  logic                   penable,
  input  logic [dataWidth-1:0]   pwdata,
  output logic [dataWidth-1:0]   prdata
);

  // Memory
  logic [dataWidth-1:0] mem [0:(1<<addrWidth)-1];

  // FSM states
  typedef enum logic [1:0] {
    IDLE   = 2'b00,
    SETUP  = 2'b01,
    ACCESS = 2'b10
  } apb_state_t;

  apb_state_t present_state, next_state;

  // ------------------------------------
  // State register
  // ------------------------------------
  always @(posedge pclk or negedge rst_n) begin
    if (!rst_n)
      present_state <= IDLE;
    else
      present_state <= next_state;
  end

  // ------------------------------------
  // Next-state logic
  // ------------------------------------
  always @(*) begin
    next_state = present_state;

    case (present_state)
      IDLE: begin
        if (psel && !penable)
          next_state = SETUP;
      end

      SETUP: begin
        if (psel && penable)
          next_state = ACCESS;
        else if (!psel)
          next_state = IDLE;
      end

      ACCESS: begin
        if (!psel)
          next_state = IDLE;
        else
          next_state = SETUP; // back-to-back transfer
      end
    endcase
  end

  // ------------------------------------
  // Output & memory logic (ACCESS only)
  // ------------------------------------
  always @(posedge pclk or negedge rst_n) begin
    if (!rst_n) begin
      prdata <= '0;
    end
    else begin
      if (present_state == ACCESS && psel && penable) begin
        if (pwrite) begin
          // WRITE transfer
          mem[paddr] <= pwdata;
        end
        else begin
          // READ transfer
          prdata <= mem[paddr];
        end
      end
    end
  end

endmodule
