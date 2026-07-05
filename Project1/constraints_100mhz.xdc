# 100 MHz constraint (10.000 ns period)
# Update the clock port name if your top-level clock is not 'clk'.

create_clock -name clk_100m -period 10.000 [get_ports clk]

# Optional: set clock uncertainty (can help timing analysis converge)
# set_clock_uncertainty 0.100 [get_clocks clk_100m]
