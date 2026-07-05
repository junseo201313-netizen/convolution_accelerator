`timescale 1ns / 1ps

module tb_project1();
    reg clk;
    reg rstb;
    reg start;
    reg layer_sel;
    reg [31:0] pixel_in;

    wire [31:0] pixel_out;
    wire output_valid;
    wire done;

    reg [31:0] input_mem [0:1023];
    reg [31:0] output1_mem [0:899];

    localparam MEM_DIR            = "C:/Users/user/Desktop/soc_proj/";
    localparam INPUT_MEM_PATH     = { MEM_DIR, "mem/input.mem" };
    localparam LAYER1_MEM_PATH    = { MEM_DIR, "mem/sw_layer1_result.mem" };
    localparam LAYER2_MEM_PATH    = { MEM_DIR, "mem/sw_layer2_result.mem" };
    localparam HW_LAYER1_MEM_PATH = { MEM_DIR, "mem/proj1_hw_layer1_result.mem" };
    localparam HW_LAYER2_MEM_PATH = { MEM_DIR, "mem/proj1_hw_layer2_result.mem" };

    integer file_out1;
    integer file_out2;
    integer out1_count;
    integer out2_count;
    integer feed_idx;



    // ----------------------------------------------
    // Instantiate your DUT here
    // Example:
    project1 dut (
        .clk            (clk),
        .rstb           (rstb),
        .start          (start),
        .layer_sel      (layer_sel),
        .pixel_in       (pixel_in),
        .pixel_out      (pixel_out),
        .output_valid   (output_valid),
        .done           (done)
    );
    // ----------------------------------------------


    always #5 clk = ~clk;

    always @(posedge clk) begin
        #1;
        if (output_valid) begin
            if (!layer_sel) begin
                $fwrite(file_out1, "%08h\n", pixel_out);
                out1_count = out1_count + 1;
            end else begin
                $fwrite(file_out2, "%08h\n", pixel_out);
                out2_count = out2_count + 1;
            end
        end
    end

	task reset;
		begin
			rstb = 1;
			@(posedge clk);
			rstb = 0;
			@(posedge clk);
			rstb = 1;
			@(posedge clk);
		end
	endtask

    task run_layer1;
    begin
        start = 0;
        layer_sel = 0;
        pixel_in = 0;

        @(posedge clk);
        start = 1;
        pixel_in = input_mem[0];

        @(posedge clk);
        start = 0;

        for (feed_idx = 1; feed_idx < 1024; feed_idx = feed_idx + 1) begin
            @(posedge clk);
            pixel_in = input_mem[feed_idx];
        end

        wait(done);
        #20;
    end
    endtask

    task run_layer2;
    begin
        start = 0;
        layer_sel = 1;
        pixel_in = 0;

        @(posedge clk);
        start = 1;
        pixel_in = output1_mem[0];

        @(posedge clk);
        start = 0;

        for (feed_idx = 1; feed_idx < 900; feed_idx = feed_idx + 1) begin
            @(posedge clk);
            pixel_in = output1_mem[feed_idx];
        end

        wait(done);
        #20;
    end
    endtask

    initial begin
        $readmemh(INPUT_MEM_PATH, input_mem);

        clk = 0;
        rstb = 1;
        start = 0;
        layer_sel = 0;
        pixel_in = 0;
        out1_count = 0;
        out2_count = 0;

        // Pass 1: input.mem -> Gaussian -> proj2_hw_layer1_result.mem
        file_out1 = $fopen(HW_LAYER1_MEM_PATH, "w");
        if (file_out1 == 0) begin
            $display("ERROR: failed to open %s", HW_LAYER1_MEM_PATH);
            $finish;
        end
        reset();
        run_layer1();
        $fclose(file_out1);
        $display("Layer 1 Gaussian output written to %s (%0d pixels)", HW_LAYER1_MEM_PATH, out1_count);

        // Pass 2: proj1_hw_layer1_result.mem -> Sobel X/Y -> proj1_hw_layer2_result.mem
        $readmemh(HW_LAYER1_MEM_PATH, output1_mem);
        file_out2 = $fopen(HW_LAYER2_MEM_PATH, "w");
        if (file_out2 == 0) begin
            $display("ERROR: failed to open %s", HW_LAYER2_MEM_PATH);
            $finish;
        end
        run_layer2();
        $fclose(file_out2);
        $display("Layer 2 Sobel output written to %s (%0d pixels)", HW_LAYER2_MEM_PATH, out2_count);

        $finish;
    end
endmodule
