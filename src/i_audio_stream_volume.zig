const com = @import("com.zig");
const wca = @import("wca.zig");

const HRESULT = com.HRESULT;

const IAudioStreamVolumeVtbl = extern struct {
    base: com.IUnknownVtbl,
    GetChannelCount: *const fn (*IAudioStreamVolume, *u32) callconv(.winapi) HRESULT,
    SetChannelVolume: *const fn (*IAudioStreamVolume, u32, f32) callconv(.winapi) HRESULT,
    GetChannelVolume: *const fn (*IAudioStreamVolume, u32, *f32) callconv(.winapi) HRESULT,
    SetAllVolumes: *const fn (*IAudioStreamVolume, u32, [*]const f32) callconv(.winapi) HRESULT,
    GetAllVolumes: *const fn (*IAudioStreamVolume, u32, [*]f32) callconv(.winapi) HRESULT,
};

pub const IAudioStreamVolume = extern struct {
    vtable: *const IAudioStreamVolumeVtbl,

    pub fn release(self: *IAudioStreamVolume) u32 {
        return @as(*com.IUnknown, @ptrCast(self)).release();
    }

    pub fn getChannelCount(self: *IAudioStreamVolume) wca.Error!u32 {
        var count: u32 = 0;
        const hr = self.vtable.GetChannelCount(self, &count);

        try wca.hresultToError(hr);

        return count;
    }

    pub fn setChannelVolume(self: *IAudioStreamVolume, channel: u32, level: f32) wca.Error!void {
        const count = try self.getChannelCount();
        if (channel >= count) return error.InvalidArgument;
        if (level < 0.0) return error.InvalidArgument;
        if (level > 1.0) return error.InvalidArgument;

        const hr = self.vtable.SetChannelVolume(self, channel, level);

        try wca.hresultToError(hr);
    }

    pub fn getChannelVolume(self: *IAudioStreamVolume, channel: u32) wca.Error!f32 {
        const count = try self.getChannelCount();
        if (channel >= count) return error.InvalidArgument;

        var level: f32 = 0;
        const hr = self.vtable.GetChannelVolume(self, channel, &level);

        try wca.hresultToError(hr);

        return level;
    }

    pub fn setAllVolumes(self: *IAudioStreamVolume, levels: []const f32) wca.Error!void {
        const count = try self.getChannelCount();
        if (levels.len != count) return error.InvalidArgument;

        const hr = self.vtable.SetAllVolumes(self, count, levels.ptr);

        try wca.hresultToError(hr);
    }

    pub fn getAllVolumes(self: *IAudioStreamVolume, levels: []f32) wca.Error!void {
        const count = try self.getChannelCount();
        if (levels.len != count) return error.InvalidArgument;

        const hr = self.vtable.GetAllVolumes(self, count, levels.ptr);

        try wca.hresultToError(hr);
    }
};
