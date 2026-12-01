// iPhone Marimba - 439710 amostras = 9.16 s a 48000 Hz
func.func @fx() -> !aud.sig<f32, 439710> attributes {llvm.emit_c_interface} {
  %o0_0 = aud.osc {freq = 523.25 : f32, shape = #aud.wave<sine>} : !aud.sig<f32, 10290>
  %n0_0 = aud.env %o0_0, 0.002, 0.2144 : !aud.sig<f32, 10290>
  %o0_1 = aud.osc {freq = 392.00 : f32, shape = #aud.wave<sine>} : !aud.sig<f32, 20580>
  %n0_1 = aud.env %o0_1, 0.002, 0.4288 : !aud.sig<f32, 20580>
  %o0_2 = aud.osc {freq = 233.08 : f32, shape = #aud.wave<sine>} : !aud.sig<f32, 20580>
  %n0_2 = aud.env %o0_2, 0.002, 0.4288 : !aud.sig<f32, 20580>
  %o0_3 = aud.osc {freq = 466.16 : f32, shape = #aud.wave<sine>} : !aud.sig<f32, 20580>
  %n0_3 = aud.env %o0_3, 0.002, 0.4288 : !aud.sig<f32, 20580>
  %o0_4 = aud.osc {freq = 220.00 : f32, shape = #aud.wave<sine>} : !aud.sig<f32, 41160>
  %n0_4 = aud.env %o0_4, 0.002, 0.8575 : !aud.sig<f32, 41160>
  %o0_5 = aud.osc {freq = 392.00 : f32, shape = #aud.wave<sine>} : !aud.sig<f32, 20580>
  %n0_5 = aud.env %o0_5, 0.002, 0.4288 : !aud.sig<f32, 20580>
  %o0_6 = aud.osc {freq = 261.63 : f32, shape = #aud.wave<sine>} : !aud.sig<f32, 10290>
  %n0_6 = aud.env %o0_6, 0.002, 0.2144 : !aud.sig<f32, 10290>
  %o0_7 = aud.osc {freq = 311.13 : f32, shape = #aud.wave<sine>} : !aud.sig<f32, 10290>
  %n0_7 = aud.env %o0_7, 0.002, 0.2144 : !aud.sig<f32, 10290>
  %o0_8 = aud.osc {freq = 349.23 : f32, shape = #aud.wave<sine>} : !aud.sig<f32, 10290>
  %n0_8 = aud.env %o0_8, 0.002, 0.2144 : !aud.sig<f32, 10290>
  %o0_9 = aud.osc {freq = 261.63 : f32, shape = #aud.wave<sine>} : !aud.sig<f32, 10290>
  %n0_9 = aud.env %o0_9, 0.002, 0.2144 : !aud.sig<f32, 10290>
  %o0_10 = aud.osc {freq = 392.00 : f32, shape = #aud.wave<sine>} : !aud.sig<f32, 20580>
  %n0_10 = aud.env %o0_10, 0.002, 0.4288 : !aud.sig<f32, 20580>
  %o0_11 = aud.osc {freq = 233.08 : f32, shape = #aud.wave<sine>} : !aud.sig<f32, 20580>
  %n0_11 = aud.env %o0_11, 0.002, 0.4288 : !aud.sig<f32, 20580>
  %o0_12 = aud.osc {freq = 466.16 : f32, shape = #aud.wave<sine>} : !aud.sig<f32, 20580>
  %n0_12 = aud.env %o0_12, 0.002, 0.4288 : !aud.sig<f32, 20580>
  %o0_13 = aud.osc {freq = 220.00 : f32, shape = #aud.wave<sine>} : !aud.sig<f32, 41160>
  %n0_13 = aud.env %o0_13, 0.002, 0.8575 : !aud.sig<f32, 41160>
  %o0_14 = aud.osc {freq = 392.00 : f32, shape = #aud.wave<sine>} : !aud.sig<f32, 20580>
  %n0_14 = aud.env %o0_14, 0.002, 0.4288 : !aud.sig<f32, 20580>
  %o0_15 = aud.osc {freq = 261.63 : f32, shape = #aud.wave<sine>} : !aud.sig<f32, 10290>
  %n0_15 = aud.env %o0_15, 0.002, 0.2144 : !aud.sig<f32, 10290>
  %o0_16 = aud.osc {freq = 311.13 : f32, shape = #aud.wave<sine>} : !aud.sig<f32, 10290>
  %n0_16 = aud.env %o0_16, 0.002, 0.2144 : !aud.sig<f32, 10290>
  %o0_17 = aud.osc {freq = 349.23 : f32, shape = #aud.wave<sine>} : !aud.sig<f32, 10290>
  %n0_17 = aud.env %o0_17, 0.002, 0.2144 : !aud.sig<f32, 10290>
  %o0_18 = aud.osc {freq = 261.63 : f32, shape = #aud.wave<sine>} : !aud.sig<f32, 10290>
  %n0_18 = aud.env %o0_18, 0.002, 0.2144 : !aud.sig<f32, 10290>
  %o0_19 = aud.osc {freq = 392.00 : f32, shape = #aud.wave<sine>} : !aud.sig<f32, 20580>
  %n0_19 = aud.env %o0_19, 0.002, 0.4288 : !aud.sig<f32, 20580>
  %o0_20 = aud.osc {freq = 233.08 : f32, shape = #aud.wave<sine>} : !aud.sig<f32, 20580>
  %n0_20 = aud.env %o0_20, 0.002, 0.4288 : !aud.sig<f32, 20580>
  %o0_21 = aud.osc {freq = 466.16 : f32, shape = #aud.wave<sine>} : !aud.sig<f32, 20580>
  %n0_21 = aud.env %o0_21, 0.002, 0.4288 : !aud.sig<f32, 20580>
  %o0_22 = aud.osc {freq = 220.00 : f32, shape = #aud.wave<sine>} : !aud.sig<f32, 38400>
  %n0_22 = aud.env %o0_22, 0.002, 0.8000 : !aud.sig<f32, 38400>
  %voice0 = aud.concat %n0_0, %n0_1, %n0_2, %n0_3, %n0_4, %n0_5, %n0_6, %n0_7, %n0_8, %n0_9, %n0_10, %n0_11, %n0_12, %n0_13, %n0_14, %n0_15, %n0_16, %n0_17, %n0_18, %n0_19, %n0_20, %n0_21, %n0_22 : !aud.sig<f32, 10290>, !aud.sig<f32, 20580>, !aud.sig<f32, 20580>, !aud.sig<f32, 20580>, !aud.sig<f32, 41160>, !aud.sig<f32, 20580>, !aud.sig<f32, 10290>, !aud.sig<f32, 10290>, !aud.sig<f32, 10290>, !aud.sig<f32, 10290>, !aud.sig<f32, 20580>, !aud.sig<f32, 20580>, !aud.sig<f32, 20580>, !aud.sig<f32, 41160>, !aud.sig<f32, 20580>, !aud.sig<f32, 10290>, !aud.sig<f32, 10290>, !aud.sig<f32, 10290>, !aud.sig<f32, 10290>, !aud.sig<f32, 20580>, !aud.sig<f32, 20580>, !aud.sig<f32, 20580>, !aud.sig<f32, 38400> -> !aud.sig<f32, 439710>
  %o1_0 = aud.osc {freq = 261.63 : f32, shape = #aud.wave<sine>} : !aud.sig<f32, 20580>
  %n1_0 = aud.env %o1_0, 0.002, 0.4288 : !aud.sig<f32, 20580>
  %o1_1 = aud.osc {freq = 523.25 : f32, shape = #aud.wave<sine>} : !aud.sig<f32, 20580>
  %n1_1 = aud.env %o1_1, 0.002, 0.4288 : !aud.sig<f32, 20580>
  %o1_2 = aud.osc {freq = 523.25 : f32, shape = #aud.wave<sine>} : !aud.sig<f32, 30870>
  %n1_2 = aud.env %o1_2, 0.002, 0.6431 : !aud.sig<f32, 30870>
  %o1_3 = aud.osc {freq = 349.23 : f32, shape = #aud.wave<sine>} : !aud.sig<f32, 41160>
  %n1_3 = aud.env %o1_3, 0.002, 0.8575 : !aud.sig<f32, 41160>
  %o1_4 = aud.osc {freq = 311.13 : f32, shape = #aud.wave<sine>} : !aud.sig<f32, 30870>
  %n1_4 = aud.env %o1_4, 0.002, 0.6431 : !aud.sig<f32, 30870>
  %o1_5 = aud.osc {freq = 466.16 : f32, shape = #aud.wave<sine>} : !aud.sig<f32, 20580>
  %n1_5 = aud.env %o1_5, 0.002, 0.4288 : !aud.sig<f32, 20580>
  %o1_6 = aud.osc {freq = 523.25 : f32, shape = #aud.wave<sine>} : !aud.sig<f32, 20580>
  %n1_6 = aud.env %o1_6, 0.002, 0.4288 : !aud.sig<f32, 20580>
  %o1_7 = aud.osc {freq = 523.25 : f32, shape = #aud.wave<sine>} : !aud.sig<f32, 20580>
  %n1_7 = aud.env %o1_7, 0.002, 0.4288 : !aud.sig<f32, 20580>
  %o1_8 = aud.osc {freq = 523.25 : f32, shape = #aud.wave<sine>} : !aud.sig<f32, 30870>
  %n1_8 = aud.env %o1_8, 0.002, 0.6431 : !aud.sig<f32, 30870>
  %o1_9 = aud.osc {freq = 349.23 : f32, shape = #aud.wave<sine>} : !aud.sig<f32, 41160>
  %n1_9 = aud.env %o1_9, 0.002, 0.8575 : !aud.sig<f32, 41160>
  %o1_10 = aud.osc {freq = 311.13 : f32, shape = #aud.wave<sine>} : !aud.sig<f32, 30870>
  %n1_10 = aud.env %o1_10, 0.002, 0.6431 : !aud.sig<f32, 30870>
  %o1_11 = aud.osc {freq = 466.16 : f32, shape = #aud.wave<sine>} : !aud.sig<f32, 20580>
  %n1_11 = aud.env %o1_11, 0.002, 0.4288 : !aud.sig<f32, 20580>
  %o1_12 = aud.osc {freq = 523.25 : f32, shape = #aud.wave<sine>} : !aud.sig<f32, 20580>
  %n1_12 = aud.env %o1_12, 0.002, 0.4288 : !aud.sig<f32, 20580>
  %o1_13 = aud.osc {freq = 523.25 : f32, shape = #aud.wave<sine>} : !aud.sig<f32, 20580>
  %n1_13 = aud.env %o1_13, 0.002, 0.4288 : !aud.sig<f32, 20580>
  %o1_14 = aud.osc {freq = 523.25 : f32, shape = #aud.wave<sine>} : !aud.sig<f32, 30870>
  %n1_14 = aud.env %o1_14, 0.002, 0.6431 : !aud.sig<f32, 30870>
  %o1_15 = aud.osc {freq = 349.23 : f32, shape = #aud.wave<sine>} : !aud.sig<f32, 38400>
  %n1_15 = aud.env %o1_15, 0.002, 0.8000 : !aud.sig<f32, 38400>
  %voice1 = aud.concat %n1_0, %n1_1, %n1_2, %n1_3, %n1_4, %n1_5, %n1_6, %n1_7, %n1_8, %n1_9, %n1_10, %n1_11, %n1_12, %n1_13, %n1_14, %n1_15 : !aud.sig<f32, 20580>, !aud.sig<f32, 20580>, !aud.sig<f32, 30870>, !aud.sig<f32, 41160>, !aud.sig<f32, 30870>, !aud.sig<f32, 20580>, !aud.sig<f32, 20580>, !aud.sig<f32, 20580>, !aud.sig<f32, 30870>, !aud.sig<f32, 41160>, !aud.sig<f32, 30870>, !aud.sig<f32, 20580>, !aud.sig<f32, 20580>, !aud.sig<f32, 20580>, !aud.sig<f32, 30870>, !aud.sig<f32, 38400> -> !aud.sig<f32, 439710>
  %o2_0 = aud.osc {freq = 261.63 : f32, shape = #aud.wave<sine>} : !aud.sig<f32, 5145>
  %n2_0 = aud.env %o2_0, 0.002, 0.1072 : !aud.sig<f32, 5145>
  %o2_1 = aud.osc {freq = 466.16 : f32, shape = #aud.wave<sine>} : !aud.sig<f32, 25725>
  %n2_1 = aud.env %o2_1, 0.002, 0.5359 : !aud.sig<f32, 25725>
  %o2_2 = aud.osc {freq = 349.23 : f32, shape = #aud.wave<sine>} : !aud.sig<f32, 30870>
  %n2_2 = aud.env %o2_2, 0.002, 0.6431 : !aud.sig<f32, 30870>
  %o2_3 = aud.osc {freq = 523.25 : f32, shape = #aud.wave<sine>} : !aud.sig<f32, 10290>
  %n2_3 = aud.env %o2_3, 0.002, 0.2144 : !aud.sig<f32, 10290>
  %o2_4 = aud.osc {freq = 174.61 : f32, shape = #aud.wave<sine>} : !aud.sig<f32, 61740>
  %n2_4 = aud.env %o2_4, 0.002, 1.2862 : !aud.sig<f32, 61740>
  %o2_5 = aud.osc {freq = 392.00 : f32, shape = #aud.wave<sine>} : !aud.sig<f32, 20580>
  %n2_5 = aud.env %o2_5, 0.002, 0.4288 : !aud.sig<f32, 20580>
  %o2_6 = aud.osc {freq = 523.25 : f32, shape = #aud.wave<sine>} : !aud.sig<f32, 15435>
  %n2_6 = aud.env %o2_6, 0.002, 0.3216 : !aud.sig<f32, 15435>
  %o2_7 = aud.osc {freq = 466.16 : f32, shape = #aud.wave<sine>} : !aud.sig<f32, 25725>
  %n2_7 = aud.env %o2_7, 0.002, 0.5359 : !aud.sig<f32, 25725>
  %o2_8 = aud.osc {freq = 349.23 : f32, shape = #aud.wave<sine>} : !aud.sig<f32, 30870>
  %n2_8 = aud.env %o2_8, 0.002, 0.6431 : !aud.sig<f32, 30870>
  %o2_9 = aud.osc {freq = 523.25 : f32, shape = #aud.wave<sine>} : !aud.sig<f32, 10290>
  %n2_9 = aud.env %o2_9, 0.002, 0.2144 : !aud.sig<f32, 10290>
  %o2_10 = aud.osc {freq = 174.61 : f32, shape = #aud.wave<sine>} : !aud.sig<f32, 61740>
  %n2_10 = aud.env %o2_10, 0.002, 1.2862 : !aud.sig<f32, 61740>
  %o2_11 = aud.osc {freq = 392.00 : f32, shape = #aud.wave<sine>} : !aud.sig<f32, 20580>
  %n2_11 = aud.env %o2_11, 0.002, 0.4288 : !aud.sig<f32, 20580>
  %o2_12 = aud.osc {freq = 523.25 : f32, shape = #aud.wave<sine>} : !aud.sig<f32, 15435>
  %n2_12 = aud.env %o2_12, 0.002, 0.3216 : !aud.sig<f32, 15435>
  %o2_13 = aud.osc {freq = 466.16 : f32, shape = #aud.wave<sine>} : !aud.sig<f32, 25725>
  %n2_13 = aud.env %o2_13, 0.002, 0.5359 : !aud.sig<f32, 25725>
  %o2_14 = aud.osc {freq = 349.23 : f32, shape = #aud.wave<sine>} : !aud.sig<f32, 30870>
  %n2_14 = aud.env %o2_14, 0.002, 0.6431 : !aud.sig<f32, 30870>
  %o2_15 = aud.osc {freq = 523.25 : f32, shape = #aud.wave<sine>} : !aud.sig<f32, 10290>
  %n2_15 = aud.env %o2_15, 0.002, 0.2144 : !aud.sig<f32, 10290>
  %o2_16 = aud.osc {freq = 174.61 : f32, shape = #aud.wave<sine>} : !aud.sig<f32, 38400>
  %n2_16 = aud.env %o2_16, 0.002, 0.8000 : !aud.sig<f32, 38400>
  %voice2 = aud.concat %n2_0, %n2_1, %n2_2, %n2_3, %n2_4, %n2_5, %n2_6, %n2_7, %n2_8, %n2_9, %n2_10, %n2_11, %n2_12, %n2_13, %n2_14, %n2_15, %n2_16 : !aud.sig<f32, 5145>, !aud.sig<f32, 25725>, !aud.sig<f32, 30870>, !aud.sig<f32, 10290>, !aud.sig<f32, 61740>, !aud.sig<f32, 20580>, !aud.sig<f32, 15435>, !aud.sig<f32, 25725>, !aud.sig<f32, 30870>, !aud.sig<f32, 10290>, !aud.sig<f32, 61740>, !aud.sig<f32, 20580>, !aud.sig<f32, 15435>, !aud.sig<f32, 25725>, !aud.sig<f32, 30870>, !aud.sig<f32, 10290>, !aud.sig<f32, 38400> -> !aud.sig<f32, 439710>
  %s1 = aud.add %voice0, %voice1 : !aud.sig<f32, 439710>
  %out = aud.add %s1, %voice2 : !aud.sig<f32, 439710>
  return %out : !aud.sig<f32, 439710>
}
