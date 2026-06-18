const std = @import("std");
const lightmix = @import("lightmix");

const SampleRate = u32;
const Channels = u16;

pub fn inner(comptime T: type, comptime S: type) type {
    const Sound = struct {
        const Self = @This();

        frequency: T,
        volume: T,
        length: usize,

        fn gen(
            self: Self,
            allocator: std.mem.Allocator,
            sample_rate: SampleRate,
            channels: Channels,
        ) S.Error!lightmix.Wave(T) {
            return S.gen(T, allocator, self.volume, self.length, self.frequency, sample_rate, channels);
        }
    };

    return struct {
        const Self = @This();
        const Error = S.Error || std.mem.Allocator.Error;

        sounds: []const Sound,

        pub fn gen(
            self: Self,
            allocator: std.mem.Allocator,
            sample_rate: SampleRate,
            channels: Channels,
            interval: usize,
            foreach: anytype,
        ) Self.Error!lightmix.Wave(T) {
            var composer = lightmix.Composer(T){ .allocator = allocator, .info = &.{}, .sample_rate = sample_rate, .channels = channels };
            defer composer.deinit();
            defer for (composer.info) |waveinfo| {
                waveinfo.wave.deinit();
            };

            var intervals: usize = 0;
            for (self.sounds) |sound| {
                var wave: lightmix.Wave(T) = try sound.gen(allocator, sample_rate, channels);
                inline for (foreach) |f| {
                    try f(T, &wave);
                }

                try composer.append(.{ .wave = wave, .start_point = intervals });
                intervals += interval;
            }

            return try composer.finalize(.{});
        }
    };
}
