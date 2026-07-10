module axi_master (
    input wire ACLK,
    input wire ARESETn,
    
    output reg [31:0] AWADDR,
    output reg AWVALID,
    input wire AWREADY,
    output reg [2:0] AWPROT,
    
    output reg [31:0] WDATA,
    output reg WVALID,
    input wire WREADY,
    output reg [3:0] WSTRB,
    
    input wire [1:0] BRESP,
    input wire BVALID,
    output reg BREADY,
    
    output reg [31:0] ARADDR,
    output reg ARVALID,
    input wire ARREADY,
    output reg [2:0] ARPROT,
    
    input wire [31:0] RDATA,
    input wire [1:0] RRESP,
    input wire RVALID,
    output reg RREADY,
    
    input wire write_start,
    input wire [31:0] target_write_addr,
    input wire [31:0] target_write_data,
    input wire [3:0]  target_write_strb,
    input wire [2:0]  target_awprot, 
    output reg write_done,
    output reg [1:0] write_resp_out,
    
    input wire read_start,
    input wire [31:0] target_read_addr,
    input wire [2:0]  target_arprot,
    output reg [31:0] read_data_out,
    output reg read_done,
    output reg [1:0] read_resp_out 
    );
    
    reg [1:0] write_state;
    localparam MW_IDLE = 2'd0;
    localparam MW_ADDR = 2'd1;
    localparam MW_DATA = 2'd2;
    localparam MW_RESP = 2'd3;
    
    reg [1:0] read_state;
    localparam MR_IDLE = 2'd0;
    localparam MR_ADDR = 2'd1;
    localparam MR_DATA = 2'd2;
    
    always @ (posedge ACLK or negedge ARESETn) begin
        if (!ARESETn) begin
            write_state   <= MW_IDLE;
            AWADDR  <= 32'd0;
            AWVALID <= 1'b0;
            AWPROT  <= 3'b000;
            WDATA   <= 32'd0;
            WVALID  <= 1'b0;
            WSTRB   <= 4'b1111;
            BREADY  <= 1'b0;
            write_done <= 1'b0;
        end
        
        else begin
             case (write_state)
                MW_IDLE: begin
                    write_done <= 1'b0;
                    if (write_start) begin
                        AWADDR  <= target_write_addr;
                        AWPROT  <= target_awprot; 
                        AWVALID <= 1'b1;
                        WSTRB   <= target_write_strb;
                        write_state <= MW_ADDR;
                    end
                end
                
                MW_ADDR: begin
                    if (AWVALID && AWREADY) begin
                        AWVALID <= 1'b0;           
                        
                        WDATA   <= target_write_data; 
                        WVALID  <= 1'b1;      
                        write_state <= MW_DATA;    
                    end
                end
                
                MW_DATA: begin
                    if (WVALID && WREADY) begin
                        WVALID <= 1'b0;               
                        BREADY <= 1'b1;        
                        write_state <= MW_RESP;      
                    end
                end
                
                MW_RESP: begin
                    if (BVALID && BREADY) begin
                        BREADY <= 1'b0;     
                        write_resp_out <= BRESP;        
                        write_done <= 1'b1;
                        write_state <= MW_IDLE;  
                    end
                end
            endcase
        end
    end
    always @(posedge ACLK or negedge ARESETn) begin
        if (!ARESETn) begin
            read_state    <= MR_IDLE;
            ARADDR        <= 32'd0;
            ARVALID       <= 1'b0;
            ARPROT        <= 3'b000;
            RREADY        <= 1'b0;
            read_data_out <= 32'd0;
            read_done     <= 1'b0;
        end else begin
            case (read_state)
                MR_IDLE: begin
                    read_done <= 1'b0; 
                    if (read_start) begin
                        ARADDR  <= target_read_addr;
                        ARPROT  <= target_arprot;
                        ARVALID <= 1'b1;
                        read_state <= MR_ADDR;
                    end
                end
                
                MR_ADDR: begin
                    if (ARVALID && ARREADY) begin
                        ARVALID <= 1'b0; 
                        RREADY  <= 1'b1; 
                        read_state <= MR_DATA;
                    end
                end
                
                MR_DATA: begin
                    if (RVALID && RREADY) begin
                        read_data_out <= RDATA;
                        read_resp_out <= RRESP;
                        RREADY <= 1'b0;
                        read_done <= 1'b1; 
                        read_state <= MR_IDLE;
                    end
                end
            endcase
        end
    end
endmodule