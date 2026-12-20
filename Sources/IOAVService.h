// IOKit içindeki belgelenmemiş IOAVService işlevleri (Apple Silicon'da DDC/CI için tek yol).
#pragma once
#include <CoreFoundation/CoreFoundation.h>
#include <IOKit/IOKitLib.h>

extern CFTypeRef _Nullable IOAVServiceCreateWithService(CFAllocatorRef _Nullable allocator, io_service_t service) CF_RETURNS_RETAINED;
extern IOReturn IOAVServiceCopyEDID(CFTypeRef _Nonnull service, CFDataRef _Nullable *_Nonnull CF_RETURNS_RETAINED edid);
extern IOReturn IOAVServiceReadI2C(CFTypeRef _Nonnull service, uint32_t chip, uint32_t offset, void *_Nonnull buffer, uint32_t size);
extern IOReturn IOAVServiceWriteI2C(CFTypeRef _Nonnull service, uint32_t chip, uint32_t address, void *_Nonnull buffer, uint32_t size);
