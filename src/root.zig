const std = @import("std");
const lightmix = @import("lightmix");

const Error = Synthesizer.Error || std.mem.Allocator.Error;
const T = f64;
const Chainer = @import("./chainer.zig").inner;
const Synthesizer = @import("./sine.zig");
const Scale = @import("./scale.zig");
const normalize = @import("./normalize.zig").inner;
const decay = @import("./decay.zig").inner;

const SAMPLE_RATE: u32 = 44100;
const CHANNELS: u16 = 1;
const BPM: usize = 120;
const MAX_VOLUME: T = 1.0;

pub fn gen(allocator: std.mem.Allocator) Error!lightmix.Wave(T) {
    const chainer = Chainer(T, Synthesizer){ .sounds = &.{
        .{ .frequency = Scale.gen(.{ .code = .c, .octave = 4 }), .volume = MAX_VOLUME, .length = spb(BPM, SAMPLE_RATE) * 2 },
        .{ .frequency = Scale.gen(.{ .code = .e, .octave = 4 }), .volume = MAX_VOLUME, .length = spb(BPM, SAMPLE_RATE) * 2 },
        .{ .frequency = Scale.gen(.{ .code = .g, .octave = 4 }), .volume = MAX_VOLUME, .length = spb(BPM, SAMPLE_RATE) * 2 },
    } };

    var result = try chainer.gen(
        allocator,
        SAMPLE_RATE,
        CHANNELS,
        spb(BPM, SAMPLE_RATE) / 2,
        &.{decay},
    );
    try normalize(T, &result, 0.95);

    return result;
}

fn spb(bpm: usize, sample_rate: u32) usize {
    const samples_per_beat: usize = @intFromFloat(@as(f32, @floatFromInt(60)) / @as(f32, @floatFromInt(bpm)) * @as(f32, @floatFromInt(sample_rate)));
    return samples_per_beat;
}
