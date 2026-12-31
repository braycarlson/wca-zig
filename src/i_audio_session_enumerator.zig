const com = @import("com.zig");
const wca = @import("wca.zig");
const IAudioSessionControl = @import("i_audio_session_control.zig").IAudioSessionControl;

const HRESULT = com.HRESULT;

const IAudioSessionEnumeratorVtbl = extern struct {
    base: com.IUnknownVtbl,
    GetCount: *const fn (*IAudioSessionEnumerator, *i32) callconv(.winapi) HRESULT,
    GetSession: *const fn (
        *IAudioSessionEnumerator,
        i32,
        *?*IAudioSessionControl,
    ) callconv(.winapi) HRESULT,
};

pub const IAudioSessionEnumerator = extern struct {
    vtable: *const IAudioSessionEnumeratorVtbl,

    pub fn release(self: *IAudioSessionEnumerator) u32 {
        return @as(*com.IUnknown, @ptrCast(self)).release();
    }

    pub fn getCount(self: *IAudioSessionEnumerator) wca.Error!i32 {
        var count: i32 = 0;
        const hr = self.vtable.GetCount(self, &count);

        try wca.hresultToError(hr);

        return count;
    }

    pub fn getSession(self: *IAudioSessionEnumerator, index: i32) wca.Error!*IAudioSessionControl {
        if (index < 0) return error.InvalidArgument;

        const count = try self.getCount();
        if (index >= count) return error.InvalidArgument;

        var session: ?*IAudioSessionControl = null;
        const hr = self.vtable.GetSession(self, index, &session);

        try wca.hresultToError(hr);

        return session orelse return wca.Error.Unexpected;
    }

    pub fn iterator(self: *IAudioSessionEnumerator) Iterator {
        return .{ .enumerator = self, .index = 0 };
    }

    pub const Iterator = struct {
        enumerator: *IAudioSessionEnumerator,
        failure: ?wca.Error = null,
        index: i32,

        pub fn next(self: *Iterator) ?*IAudioSessionControl {
            const count = self.enumerator.getCount() catch |err| {
                self.failure = err;

                return null;
            };

            if (self.index >= count) return null;

            const session = self.enumerator.getSession(self.index) catch |err| {
                self.failure = err;

                return null;
            };

            self.index += 1;

            return session;
        }
    };
};
