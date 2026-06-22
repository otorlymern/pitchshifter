Engine_Pitchshifter : CroneEngine {
  var <>synth;

  *new { |context, doneCallback| ^super.new(context, doneCallback) }

  alloc {
    SynthDef(\pitchshifter, { |inL, inR, out, pitch=1.0, wet=1.0, input_gain=1.0, output_gain=1.0, bypass=0|
      var dry, mono, shifted, mixed, bypassed, safePitch, wetLag, bypassLag, inLag, outLag;

      dry = [In.ar(inL), In.ar(inR)];
      inLag = Lag.kr(input_gain.clip(0, 2), 0.02);
      outLag = Lag.kr(output_gain.clip(0, 2), 0.02);
      wetLag = Lag.kr(wet.clip(0, 1), 0.02);
      bypassLag = Lag.kr(bypass.clip(0, 1), 0.01);
      safePitch = Lag.kr(pitch.clip(0.667, 1.5), 0.04);

      dry = LeakDC.ar(dry * inLag);
      mono = dry[0] + dry[1];

      shifted = PitchShift.ar(
        mono,
        0.08,
        safePitch,
        0.0,
        0.0
      );
      shifted = [shifted, shifted];

      mixed = ((dry * (1 - wetLag)) + (shifted * wetLag)) * outLag;
      bypassed = (mixed * (1 - bypassLag)) + (dry * outLag * bypassLag);

      Out.ar(out, Limiter.ar(bypassed, 0.95, 0.01));
    }).add;

    context.server.sync;

    this.synth = Synth(\pitchshifter, [
      \inL, context.in_b[0].index,
      \inR, context.in_b[1].index,
      \out, context.out_b.index,
      \pitch, 1.0,
      \wet, 1.0,
      \input_gain, 1.0,
      \output_gain, 1.0,
      \bypass, 0
    ], context.xg);

    this.addCommand("pitch", "f", { |msg| synth.set(\pitch, msg[1]) });
    this.addCommand("wet", "f", { |msg| synth.set(\wet, msg[1]) });
    this.addCommand("input_gain", "f", { |msg| synth.set(\input_gain, msg[1]) });
    this.addCommand("output_gain", "f", { |msg| synth.set(\output_gain, msg[1]) });
    this.addCommand("bypass", "i", { |msg| synth.set(\bypass, msg[1]) });
  }

  free {
    synth.free;
    synth = nil;
  }
}
