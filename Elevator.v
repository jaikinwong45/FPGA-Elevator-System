
module Elevator (
    input CLOCK_50,
    input KEY0,
	 input KEY1,

    input R1, R2, R3,
    input PB1, PB2, PB3,

    output MotorUp,
    output MotorDown,

    output LED0, LED1, LED2,
    output LED3, LED4, LED5,
    output LED6, LED7,

    output SEG_A,
    output SEG_B,
    output SEG_C,
    output SEG_D,
    output SEG_E,
    output SEG_F,
    output SEG_G
);

// State definitions
localparam S0 = 3'b000;
localparam S1 = 3'b001;
localparam S2 = 3'b010;
localparam S3 = 3'b011;
localparam S4 = 3'b100;
localparam S5 = 3'b101;

reg [2:0] state, next_state;
reg [1:0] T, next_T;

// Seven-segment flashing timer
reg [24:0] blink_counter;
reg blink;

// Motor travel timeout
// Zero disables physical motor movement.
// Set after measuring normal travel time.
localparam integer MAX_TRAVEL_CYCLES = 450000000;

reg [31:0] travel_count;
reg fault;

// Input synchronization
reg [5:0] sync1, sync2;

always @(posedge CLOCK_50) begin
    if (!KEY0) begin
        sync1 <= 6'b0;
        sync2 <= 6'b0;
    end
    else begin
        sync1 <= {PB3, PB2, PB1, R1, R3, R2};
        sync2 <= sync1;
    end
end

// Corrected reed switch mapping
wire floor1 = sync2[0];
wire floor2 = sync2[1];
wire floor3 = sync2[2];

// Pushbutton signals
wire button1 = sync2[3];
wire button2 = sync2[4];
wire button3 = sync2[5];

// State and target registers
always @(posedge CLOCK_50) begin
    if (!KEY0) begin
        state <= S5;
        T <= 2'd0;
    end
    else begin
        state <= next_state;
        T <= next_T;
    end
end

// Next-state logic
always @(*) begin

    next_state = state;
    next_T = T;

    case (state)

        // Stopped at floor 1
        S0: begin
            if (button2) begin
                next_T = 2'd2;
                next_state = S3;
            end
            else if (button3) begin
                next_T = 2'd3;
                next_state = S3;
            end
        end

        // Stopped at floor 2
        S1: begin
            if (button1) begin
                next_T = 2'd1;
                next_state = S4;
            end
            else if (button3) begin
                next_T = 2'd3;
                next_state = S3;
            end
        end

        // Stopped at floor 3
        S2: begin
            if (button1) begin
                next_T = 2'd1;
                next_state = S4;
            end
            else if (button2) begin
                next_T = 2'd2;
                next_state = S4;
            end
        end

        // Moving up
        S3: begin
            if (floor2 && T == 2'd2)
                next_state = S1;
            else if (floor3 && T == 2'd3)
                next_state = S2;
        end

        // Moving down
        S4: begin
            if (floor1 && T == 2'd1)
                next_state = S0;
            else if (floor2 && T == 2'd2)
                next_state = S1;
        end

        // Unknown position
        S5: begin
            if (floor1 && !floor2 && !floor3)
                next_state = S0;
            else if (!floor1 && floor2 && !floor3)
                next_state = S1;
            else if (!floor1 && !floor2 && floor3)
                next_state = S2;
        end

        default: begin
            next_state = S5;
            next_T = 2'd0;
        end

    endcase
end

// Moore output logic
wire U = (state == S3);
wire D = (state == S4);

// ======================================
// MOTOR PROTECTION LOGIC
// ======================================

// Detect conflicting reed switch readings
wire sensor_conflict =
    (floor1 && floor2) ||
    (floor1 && floor3) ||
    (floor2 && floor3);

// Detect unexpected endpoint arrival
wire endpoint_fault =
    (U && floor3 && T != 2'd3) ||
    (D && floor1 && T != 2'd1);

// Detect travel timeout
wire timeout =
    (MAX_TRAVEL_CYCLES > 0) &&
    (travel_count >= MAX_TRAVEL_CYCLES);

// Fault and timer registers
always @(posedge CLOCK_50) begin
    if (!KEY0) begin
        travel_count <= 32'd0;
        fault <= 1'b0;
    end
    else begin

        if ((U || D) && !fault && !timeout)
            travel_count <= travel_count + 1'b1;

        else if (!U && !D)
            travel_count <= 32'd0;

        if (!KEY1 || timeout || endpoint_fault ||
    sensor_conflict || (U && D))
    fault <= 1'b1;
    end
end

// Motor permission
wire motor_enable =
    KEY0 &&
    KEY1 &&
    !fault &&
    !timeout &&
    !sensor_conflict &&
    !endpoint_fault &&
    (MAX_TRAVEL_CYCLES > 0);

// Physical motor outputs
assign MotorUp =
    motor_enable && U && !D && !floor3;

assign MotorDown =
    motor_enable && D && !U && !floor1;

// ======================================
// LED INDICATORS
// ======================================

// Reed switch indicators
assign LED0 = floor1;
assign LED1 = floor2;
assign LED2 = floor3;

// Pushbutton indicators
assign LED3 = button1;
assign LED4 = button2;
assign LED5 = button3;

// Actual motor direction indicators
assign LED6 = MotorUp;
assign LED7 = MotorDown;
// ======================================
// FLASHING DESTINATION TIMER
// ======================================

always @(posedge CLOCK_50) begin
    if (!KEY0 || fault) begin
        blink_counter <= 0;
        blink <= 1'b1;
    end
    else if (state == S3 || state == S4) begin
        if (blink_counter == 25'd24999999) begin
            blink_counter <= 0;
            blink <= ~blink;
        end
        else begin
            blink_counter <= blink_counter + 1'b1;
        end
    end
    else begin
        blink_counter <= 0;
        blink <= 1'b1;
    end
end

// ======================================
// SEVEN-SEGMENT DISPLAY
// ======================================

assign {SEG_A, SEG_B, SEG_C, SEG_D,
        SEG_E, SEG_F, SEG_G} =

    (!KEY1 || fault) ? 7'b0110000 :
    (!KEY0)          ? 7'b1111111 :

    (state == S0) ? 7'b1001111 :
    (state == S1) ? 7'b0010010 :
    (state == S2) ? 7'b0000110 :

    ((state == S3 || state == S4) && blink) ?
    (
        (T == 2'd1) ? 7'b1001111 :
        (T == 2'd2) ? 7'b0010010 :
        (T == 2'd3) ? 7'b0000110 :
                       7'b1111111
    ) :

    7'b1111111;

endmodule
