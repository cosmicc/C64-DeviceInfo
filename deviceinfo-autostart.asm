// C64 hardware information detection and display
// Detects video standard, REU presence and size, SID chip count and model, disk drive presence, type, and status
// Ram Expanders presence and size, and RTC presence and source. Displays results as text on the screen.
// Rykker 2026

.pc = $0801
    .word basicLineNext
    .word 10
    .byte $9e, $20
    .text "24576"
    .byte 0
basicLineNext:
    .word 0

.pc = $6000

.const CHROUT = $ffd2
.const PLOT   = $fff0

.const READST = $ffb7
.const SETLFS = $ffba
.const SETNAM = $ffbd
.const OPENK  = $ffc0
.const CLOSEK = $ffc3
.const CHKIN  = $ffc6
.const CHKOUT = $ffc9
.const CLRCHN = $ffcc
.const CHRIN  = $ffcf
.const RESTOR = $ff8a

// 0 = force full probe mode (REU/GeoRAM at $DE/$DF enabled; may upset SS5)
// 1 = force Super Snapshot-safe mode (skip dangerous $DE00/$DF00 probes)
// 2 = auto (best-effort SS5 detect via read-only $DE00 signature)
.const CART_IO_SAFE_MODE_DEFAULT = 2

.const VIC_CTRL1  = $d011
.const VIC_RASTER = $d012

.const CPU_BENCH_FRAMES        = 8
.const CPU_BENCH_CHUNK_LOOPS   = $40
.const CPU_BENCH_STOCK_PAL     = 460
.const CPU_BENCH_STOCK_NTSC    = 400

.const REU_STATUS   = $df00
.const REU_CMD      = $df01
.const REU_C64LO    = $df02
.const REU_C64HI    = $df03
.const REU_REULO    = $df04
.const REU_REUHI    = $df05
.const REU_REUBANK  = $df06
.const REU_LENLO    = $df07
.const REU_LENHI    = $df08
.const REU_CTRL     = $df0a

.const GEO_WINDOW = $de00
.const GEO_PAGE   = $dffe
.const GEO_BANK   = $dfff

.const SID_BASE        = $d400
.const SID_V3_FREQ_LO  = $0e
.const SID_V3_FREQ_HI  = $0f
.const SID_V3_CTRL     = $12
.const SID_OSC3        = $1b
.const SID_PROBE_COUNT = 9

.const COLOR_CURRENT = $0286
.const COLOR_WHITE   = $01
.const COLOR_RED     = $0a
.const COLOR_GREEN   = $05
.const COLOR_YELLOW  = $07

.const ZP_PTRLO      = $fb
.const ZP_PTRHI      = $fc
.const SID_ZP_PTRLO  = $fd
.const SID_ZP_PTRHI  = $fe

.const VIDEO_UNKNOWN = 0
.const VIDEO_PAL     = 1
.const VIDEO_NTSC    = 2

.const SIDMODEL_UNKNOWN = 0
.const SIDMODEL_6581    = 1
.const SIDMODEL_8580    = 2

.const DRIVE_TYPE_NONE    = 0
.const DRIVE_TYPE_1541    = 1
.const DRIVE_TYPE_1571    = 2
.const DRIVE_TYPE_1581    = 3
.const DRIVE_TYPE_UNKNOWN = 4

.const DRIVE_LFN      = 15
.const DRIVE_SEC_ADDR = 15
.const DRIVE_BUF_MAX  = 63
.const DRIVE_CMD_LEN  = 2
.const DRIVE_STATUS_UNKNOWN  = $ff
.const DRIVE_STATUS_NO_DRIVE = $fe
.const DRIVE_STATUS_TEXT_MAX = 24

.const IEC_SCAN_FIRST_DEV = 4
.const IEC_SCAN_LAST_DEV  = 30
.const IEC_PROBE_LFN      = 14
.const IEC_PROBE_SA_CMD   = 15

.const RTC_SCAN_FIRST_DEV = 8
.const RTC_SCAN_LAST_DEV  = 11
.const RTC_LFN            = 2
.const RTC_SA             = 2
.const RTC_BUF_MAX        = 31
.const RTC_CMD1           = $01
.const RTC_CMD2           = $26
.const RTC_SOURCE_NONE    = 0
.const RTC_SOURCE_IEC     = 1
.const RTC_SOURCE_MMIO    = 2
.const RTC_MMIO_PROBE_COUNT = 5

.const RTCREG_SEC   = $00
.const RTCREG_MIN   = $02
.const RTCREG_HOUR  = $04
.const RTCREG_DOW   = $06
.const RTCREG_DOM   = $07
.const RTCREG_MON   = $08
.const RTCREG_YEAR  = $09
.const RTCREG_REGA  = $0a
.const RTCREG_REGB  = $0b
.const RTCREG_REGC  = $0c
.const RTCREG_REGD  = $0d

.const CHR_REVERSE_ON  = $12
.const CHR_REVERSE_OFF = $92
.const CHR_CLEAR       = $93
.const PALETTE_START_COL = 4
.const PALETTE_START_ROW = 0
.const PALETTE_BLOCK_W   = 2
.const PALETTE_BLOCK_H   = 3
.const PALETTE_COLOR_COUNT = 16

.const CPU_PORT = $01

.const BASICROM_UNKNOWN   = 0
.const BASICROM_STOCK_V2  = 1
.const BASICROM_STOCK_V70 = 2
.const BASICROM_CUSTOM    = 3

.const KERNALROM_UNKNOWN = 0
.const KERNALROM_STOCK   = 1
.const KERNALROM_JIFFY   = 2
.const KERNALROM_CUSTOM  = 3

.const MACHMODE_UNKNOWN = 0
.const MACHMODE_C64     = 1
.const MACHMODE_C128    = 2

.const MACHMODEL_UNKNOWN = 0
.const MACHMODEL_C64     = 1
.const MACHMODEL_C64C    = 2
.const MACHMODEL_C128    = 3

.const RAMSIZE_UNKNOWN = 0
.const RAMSIZE_32KB    = 1
.const RAMSIZE_64KB    = 2
.const RAMSIZE_128KB   = 3
.const RAMSIZE_256KB   = 4
.const RAMSIZE_512KB   = 5
.const RAMSIZE_1MB     = 6
.const RAMSIZE_2MB     = 7
.const RAMSIZE_4MB     = 8
.const RAMSIZE_8MB     = 9
.const RAMSIZE_16MB    = 10

start:
    pha
    txa
    pha
    tya
    pha

    lda ZP_PTRLO
    sta saveFB
    lda ZP_PTRHI
    sta saveFC
    lda SID_ZP_PTRLO
    sta saveFD
    lda SID_ZP_PTRHI
    sta saveFE

    lda #0
    sta reuPresent
    sta videoStandard
    sta sidModelCode
    sta geoPresent
    sta geoSizeBanks
    sta ramCartPresent
    sta ramCartSizeCode
    sta ramLinkPresent
    sta ramLinkSizeCode
    sta ramProbeDone
    sta cartActiveMask
    sta rtcFound
    sta rtcTimeLen
    sta basicRomCode
    sta kernalRomCode
    sta machineModeCode
    sta machineModelCode

    lda #CART_IO_SAFE_MODE_DEFAULT
    cmp #2
    bne initCartIoSafeModeForced
    jsr AutoDetectCartIoSafeMode
    jmp initCartIoSafeModeDone
initCartIoSafeModeForced:
    sta cartIoSafeMode
initCartIoSafeModeDone:
    lda #CHR_CLEAR
    jsr CHROUT

    jsr DrawColorPaletteStrip
    jsr PrintCR

    // MODE / MODEL section (before VIDEO as requested)
    jsr DetectROMInfo
    jsr DetectSIDModel
    jsr DetectMachineModeAndModel
    jsr PrintMachineSection

    // VIDEO section
    jsr DetectVideoStandard
    jsr MeasureCPUSpeedRelative
    jsr PrintCPUSpeed
    jsr PrintVideoStandard

    // REU section
    jsr DetectREU
    bcc reuNotDetected
    lda #1
    sta reuPresent
    jsr ProbeREUSize
    jmp reuPrintLine
reuNotDetected:
    lda #0
    sta reuPresent
reuPrintLine:
    jsr PrintREULine

AfterREU:
    // SID section
    jsr DetectSIDCount
    jsr PrintSIDLine

    // DRIVE section (8 and 9)
    jsr DetectDrive8
    jsr DetectDrive9
    jsr PrintDrive8
    jsr PrintDrive9

    // EXTRA RAM (non-REU) section
    jsr DetectGeoNeoRAM
    jsr DetectRAMCart
    jsr DetectRAMLink
    jsr BuildExtraRamSummary
    jsr PrintExtraRAMSummary

    // Cartridge status section (active ROM windows)
    jsr DetectCartridgeStatus
    jsr PrintCartridgeStatus
    jsr PrintCR

    // ROM section
    jsr PrintROMSection
    jsr PrintCR

    // RTC section (IEC first, then MMIO DS12C887 fallback)
    jsr DetectRTCAnySource
    jsr PrintRTCSection

    // Restore user-visible text/cursor colors as the final step.
    jsr SetCurrentColorAndCursorBlockWhite

Done:
    // Restore default KERNAL I/O channels/vectors before returning to BASIC.
    jsr CLRCHN
    jsr RESTOR

    lda saveFB
    sta ZP_PTRLO
    lda saveFC
    sta ZP_PTRHI
    lda saveFD
    sta SID_ZP_PTRLO
    lda saveFE
    sta SID_ZP_PTRHI

    pla
    tay
    pla
    tax
    pla
    rts

DetectVideoStandard:
    // Measure the highest low raster byte while the raster high bit is set.
    // PAL reaches line 311 (low byte ~55), NTSC reaches ~262 (low byte ~6).
    lda #VIDEO_UNKNOWN
    sta videoStandard

    lda VIC_CTRL1
    bpl videoWaitHighStart
videoWaitCurrentHighEnd:
    lda VIC_CTRL1
    bmi videoWaitCurrentHighEnd

videoWaitHighStart:
    lda VIC_CTRL1
    bpl videoWaitHighStart

    lda #0
    sta videoMaxLow
videoMeasureHigh:
    lda VIC_RASTER
    cmp videoMaxLow
    bcc videoNoUpdate
    sta videoMaxLow
videoNoUpdate:
    lda VIC_CTRL1
    bmi videoMeasureHigh

    lda videoMaxLow
    cmp #$14
    bcc videoIsNTSC

    lda #VIDEO_PAL
    sta videoStandard
    rts

videoIsNTSC:
    lda #VIDEO_NTSC
    sta videoStandard
    rts

// Best-effort automatic detection for Super Snapshot v5:
// SS5 mirrors a ROM page at IO1 ($DE00-$DEFF) on reads. The first bytes of the
// mirrored page are stable across the v5 ROMs checked locally, so we can avoid
// dangerous $DE00/$DF00 writes when that signature is present.
//
// Output: cartIoSafeMode = 1 if SS5 signature matched, else 0.
AutoDetectCartIoSafeMode:
    lda #0
    sta cartIoSafeMode

    lda $de00
    cmp #$02
    bne autoCartModeDone
    lda $de01
    cmp #$01
    bne autoCartModeDone
    lda $de02
    cmp #$8d
    bne autoCartModeDone
    lda $de03
    cmp #$00
    bne autoCartModeDone
    lda $de04
    cmp #$de
    bne autoCartModeDone
    lda $de05
    cmp #$68
    bne autoCartModeDone
    lda $de06
    cmp #$40
    bne autoCartModeDone
    lda $de07
    cmp #$48
    bne autoCartModeDone
    lda $de08
    cmp #$08
    bne autoCartModeDone
    lda $de09
    cmp #$08
    bne autoCartModeDone
    lda $de0a
    cmp #$20
    bne autoCartModeDone
    lda $de0b
    cmp #$18
    bne autoCartModeDone

    lda #1
    sta cartIoSafeMode

autoCartModeDone:
    rts

// Detect by register readback + a small DMA round-trip test.
DetectREU:
    lda cartIoSafeMode
    beq detectReuDoProbe

    // Super Snapshot-safe path: avoid touching $DF00 REU registers.
    clc
    rts

detectReuDoProbe:

    lda #$00
    sta REU_CTRL

    lda #$01
    sta REU_C64LO
    lda #$02
    sta REU_C64HI
    lda #$03
    sta REU_REULO
    lda #$04
    sta REU_REUHI

    lda REU_C64LO
    cmp #$01
    bne detectReuFail
    lda REU_C64HI
    cmp #$02
    bne detectReuFail
    lda REU_REULO
    cmp #$03
    bne detectReuFail
    lda REU_REUHI
    cmp #$04
    bne detectReuFail

    ldx #0
    lda #$5a
    sta buf
    jsr REU_Store_Byte_Bank0Addr0

    lda #$00
    sta buf
    ldx #0
    jsr REU_Fetch_Byte_Bank0Addr0
    lda buf
    cmp #$5a
    bne detectReuFail

    sec
    rts

detectReuFail:
    clc
    rts

// Probe standard and extended REU clone sizes by checking when bank 0 aliases.
// Banks are 64 KB each: 2=128 KB, 4=256 KB, 8=512 KB, 16=1 MB, 32=2 MB,
// 64=4 MB, 128=8 MB, 256=16 MB.
ProbeREUSize:
    lda #$00
    sta REU_CTRL

    ldx #0
reuProbeWriteLoop:
    txa
    eor #$a5
    sta buf
    jsr REU_Store_Byte_Bank0Addr0
    inx
    bne reuProbeWriteLoop

    ldx #0
    jsr REU_Fetch_Byte_Bank0Addr0
    lda buf
    sta refVal

    // 0 means no alias seen in banks 1..255, so treat as 256 banks (16 MB).
    lda #0
    sta sizeBanks

    ldx #1
reuProbeReadLoop:
    jsr REU_Fetch_Byte_Bank0Addr0
    lda buf
    cmp refVal
    bne reuProbeNext
    stx sizeBanks
    rts

reuProbeNext:
    inx
    bne reuProbeReadLoop
    rts

REU_Store_Byte_Bank0Addr0:
    lda #<buf
    sta REU_C64LO
    lda #>buf
    sta REU_C64HI

    lda #$00
    sta REU_REULO
    sta REU_REUHI
    stx REU_REUBANK

    lda #$01
    sta REU_LENLO
    lda #$00
    sta REU_LENHI

    lda #$90          // STASH (C64 -> REU), execute now
    sta REU_CMD
    rts

REU_Fetch_Byte_Bank0Addr0:
    lda #<buf
    sta REU_C64LO
    lda #>buf
    sta REU_C64HI

    lda #$00
    sta REU_REULO
    sta REU_REUHI
    stx REU_REUBANK

    lda #$01
    sta REU_LENLO
    lda #$00
    sta REU_LENHI

    lda #$91          // FETCH (REU -> C64), execute now
    sta REU_CMD
    rts

DetectSIDCount:
    // Base C64 SID at $D400 is always counted as 1.
    lda #1
    sta sidCount
    lda #0
    sta sidD4xxFound
    sta sidAtD500
    sta sidAtD600
    sta sidAtD700
    sta sidAtDE00
    sta sidAtDF00

    ldx #0
sidDetectLoop:
    lda sidProbeTableLo,x
    sta SID_ZP_PTRLO
    lda sidProbeTableHi,x
    sta SID_ZP_PTRHI

    // Common stereo-SID address ranges in $D4xx can mirror each other
    // depending on board decode. Count only the first hit in that alias group.
    jsr IsD4xxAliasProbeAddress
    bcc sidCheckReuConflict
    lda sidD4xxFound
    bne sidNextCandidate

    // Avoid probing REU registers as a SID when an REU is present at $DF00.
sidCheckReuConflict:
    lda reuPresent
    beq sidProbeCandidate
    lda SID_ZP_PTRHI
    cmp #$df
    bne sidProbeCandidate
    lda SID_ZP_PTRLO
    bne sidProbeCandidate
    jmp sidNextCandidate

sidProbeCandidate:
    lda cartIoSafeMode
    beq sidProbeCandidateOk

    // Do not probe cartridge I/O space ($DE00/$DF00) as possible SIDs.
    lda SID_ZP_PTRLO
    bne sidProbeCandidateOk
    lda SID_ZP_PTRHI
    cmp #$de
    beq sidNextCandidate
    cmp #$df
    beq sidNextCandidate
sidProbeCandidateOk:
    // Require three consecutive probe passes to reduce occasional false positives
    // on floating/aliased IO addresses.
    jsr ProbeExtraSIDAtPtr
    bcc sidNextCandidate
    jsr SIDProbeDelay
    jsr ProbeExtraSIDAtPtr
    bcc sidNextCandidate
    jsr SIDProbeDelay
    jsr ProbeExtraSIDAtPtr
    bcc sidNextCandidate
    inc sidCount
    jsr MarkExactExtraSIDHit
    jsr IsD4xxAliasProbeAddress
    bcc sidNextCandidate
    lda #1
    sta sidD4xxFound

sidNextCandidate:
    inx
    cpx #SID_PROBE_COUNT
    bne sidDetectLoop
    rts

IsD4xxAliasProbeAddress:
    lda SID_ZP_PTRHI
    cmp #$d4
    bne d4AliasNo
    lda SID_ZP_PTRLO
    cmp #$20
    beq d4AliasYes
    cmp #$40
    beq d4AliasYes
    cmp #$60
    beq d4AliasYes
    cmp #$80
    beq d4AliasYes
d4AliasNo:
    clc
    rts
d4AliasYes:
    sec
    rts

MarkExactExtraSIDHit:
    lda SID_ZP_PTRHI
    cmp #$d5
    bne markSidMaybeD6
    lda SID_ZP_PTRLO
    bne markSidDone
    lda #1
    sta sidAtD500
    rts

markSidMaybeD6:
    lda SID_ZP_PTRHI
    cmp #$d6
    bne markSidMaybeD7
    lda SID_ZP_PTRLO
    bne markSidDone
    lda #1
    sta sidAtD600
    rts

markSidMaybeD7:
    lda SID_ZP_PTRHI
    cmp #$d7
    bne markSidMaybeDE
    lda SID_ZP_PTRLO
    bne markSidDone
    lda #1
    sta sidAtD700
    rts

markSidMaybeDE:
    lda SID_ZP_PTRHI
    cmp #$de
    bne markSidMaybeDF
    lda SID_ZP_PTRLO
    bne markSidDone
    lda #1
    sta sidAtDE00
    rts

markSidMaybeDF:
    lda SID_ZP_PTRHI
    cmp #$df
    bne markSidDone
    lda SID_ZP_PTRLO
    bne markSidDone
    lda #1
    sta sidAtDF00

markSidDone:
    rts

// Best-effort extra SID probe:
// - drive candidate voice 3 oscillator and sample OSC3
// - reject mirrors of the base SID by checking whether base OSC3 moves too
ProbeExtraSIDAtPtr:
    txa
    pha

    // Quiet base SID voice 3 so mirrors can be detected.
    lda #$00
    sta SID_BASE + SID_V3_FREQ_LO
    sta SID_BASE + SID_V3_FREQ_HI
    sta SID_BASE + SID_V3_CTRL

    jsr SIDProbeDelay
    lda SID_BASE + SID_OSC3
    sta sidBase0

    // Program candidate voice 3 (gate off, waveform on, high frequency).
    ldy #SID_V3_FREQ_LO
    lda #$ff
    sta (SID_ZP_PTRLO),y
    iny
    sta (SID_ZP_PTRLO),y

    ldy #SID_V3_CTRL
    lda #$20
    sta (SID_ZP_PTRLO),y

    // Read candidate OSC3 several times; a real SID should vary over time.
    jsr SIDProbeDelay
    ldy #SID_OSC3
    lda (SID_ZP_PTRLO),y
    sta sidSample0

    jsr SIDProbeDelay
    ldy #SID_OSC3
    lda (SID_ZP_PTRLO),y
    sta sidSample1

    jsr SIDProbeDelay
    ldy #SID_OSC3
    lda (SID_ZP_PTRLO),y
    sta sidSample2

    jsr SIDProbeDelay
    ldy #SID_OSC3
    lda (SID_ZP_PTRLO),y
    sta sidSample3

    // If this address is just a mirror of the base SID, base OSC3 will move too.
    jsr SIDProbeDelay
    lda SID_BASE + SID_OSC3
    sta sidBase1

    jsr SIDProbeDelay
    lda SID_BASE + SID_OSC3
    sta sidBase2

    // Stop the test oscillator(s).
    ldy #SID_V3_CTRL
    lda #$00
    sta (SID_ZP_PTRLO),y
    sta SID_BASE + SID_V3_CTRL

    // Mirror of the base SID -> not an extra SID chip.
    lda sidBase1
    cmp sidBase0
    bne sidProbeAbsent
    lda sidBase2
    cmp sidBase0
    bne sidProbeAbsent

    // Candidate must show oscillator movement.
    lda sidSample1
    cmp sidSample0
    bne sidProbePresent
    lda sidSample2
    cmp sidSample0
    bne sidProbePresent
    lda sidSample3
    cmp sidSample0
    bne sidProbePresent

sidProbeAbsent:
    pla
    tax
    clc
    rts

sidProbePresent:
    pla
    tax
    sec
    rts

SIDProbeDelay:
    lda #$08
    sta sidDelay
sidProbeDelayOuter:
    ldx #$ff
sidProbeDelayInner:
    dex
    bne sidProbeDelayInner
    dec sidDelay
    bne sidProbeDelayOuter
    rts

DetectSIDModel:
    // Take multiple samples and use a majority vote for better stability.
    lda #0
    sta sidModelVotes6581
    sta sidModelVotes8580

    jsr SIDProbeDelay
    jsr SIDProbeDelay

    lda #9
    sta sidModelSamplesLeft
detectSidModelLoop:
    jsr ProbeSIDModelOnce
    lda sidModelCode
    cmp #SIDMODEL_6581
    bne detectSidModelCheck8580
    inc sidModelVotes6581
    jmp detectSidModelNext

detectSidModelCheck8580:
    cmp #SIDMODEL_8580
    bne detectSidModelNext
    inc sidModelVotes8580

detectSidModelNext:
    jsr SIDProbeDelay
    dec sidModelSamplesLeft
    bne detectSidModelLoop

    lda sidModelVotes6581
    cmp sidModelVotes8580
    bcc detectSidModelMaybe8580
    beq detectSidModelUnknown
    lda sidModelVotes6581
    beq detectSidModelUnknown
    lda #SIDMODEL_6581
    sta sidModelCode
    rts

detectSidModelMaybe8580:
    lda sidModelVotes8580
    cmp sidModelVotes6581
    bcc detectSidModelUnknown
    lda sidModelVotes8580
    beq detectSidModelUnknown
    lda #SIDMODEL_8580
    sta sidModelCode
    rts

detectSidModelUnknown:
    lda #SIDMODEL_UNKNOWN
    sta sidModelCode
    rts

ProbeSIDModelOnce:
    lda #SIDMODEL_UNKNOWN
    sta sidModelCode
    lda #0
    sta sidProbeModelVotes6581
    sta sidProbeModelVotes8580

    // Reset voice 3 oscillator state.
    lda #$00
    sta SID_BASE + SID_V3_CTRL
    sta SID_BASE + SID_V3_FREQ_LO
    sta SID_BASE + SID_V3_FREQ_HI

    // TEST bit resets the oscillator/phase.
    lda #$08
    sta SID_BASE + SID_V3_CTRL
    jsr SIDProbeDelay
    jsr SIDProbeDelay

    // Start voice 3 sawtooth at max frequency (gate off, so no note-on).
    lda #$ff
    sta SID_BASE + SID_V3_FREQ_LO
    sta SID_BASE + SID_V3_FREQ_HI
    lda #$20
    sta SID_BASE + SID_V3_CTRL

    jsr SIDProbeDelay
    jsr SIDProbeDelay
    lda #8
    sta sidProbeModelSamplesLeft
probeSidModelSampleLoop:
    lda SID_BASE + SID_OSC3
    and #$03
    cmp #$03
    bne probeSidModelCheck8580BitPattern
    inc sidProbeModelVotes6581
    jmp probeSidModelSampleNext

probeSidModelCheck8580BitPattern:
    cmp #$02
    bne probeSidModelSampleNext
    inc sidProbeModelVotes8580

probeSidModelSampleNext:
    jsr SIDProbeDelay
    dec sidProbeModelSamplesLeft
    bne probeSidModelSampleLoop

    lda sidProbeModelVotes6581
    cmp sidProbeModelVotes8580
    bcc probeSidModelChoose8580
    beq probeSidModelDone
    lda #SIDMODEL_6581
    sta sidModelCode
    jmp probeSidModelDone

probeSidModelChoose8580:
    lda #SIDMODEL_8580
    sta sidModelCode

probeSidModelDone:
    lda #$00
    sta SID_BASE + SID_V3_CTRL
    rts

DetectDrive8:
    lda #8
    jsr DetectDriveType
    sta drive8Type
    cmp #DRIVE_TYPE_NONE
    bne detectDrive8Status
    lda #DRIVE_STATUS_NO_DRIVE
    sta drive8StatusCode
    lda #0
    sta drive8StatusTextBuf
    rts
detectDrive8Status:
    jsr DetectDriveStatus8
    rts

DetectDrive9:
    lda #9
    jsr DetectDriveType
    sta drive9Type
    cmp #DRIVE_TYPE_NONE
    bne detectDrive9Status
    lda #DRIVE_STATUS_NO_DRIVE
    sta drive9StatusCode
    lda #0
    sta drive9StatusTextBuf
    rts
detectDrive9Status:
    jsr DetectDriveStatus9
    rts

DetectDriveType:
    sta driveDevice
    jsr ClearDriveBuffer

    // "UI" (soft reset) usually returns the DOS banner with the drive model.
    lda #DRIVE_CMD_LEN
    ldx #<cmdDriveInit
    ldy #>cmdDriveInit
    jsr SETNAM

    lda #DRIVE_LFN
    ldx driveDevice
    ldy #DRIVE_SEC_ADDR
    jsr SETLFS

    jsr OPENK
    bcc driveOpenOk

    lda #DRIVE_TYPE_NONE
    rts

driveOpenOk:
    ldx #DRIVE_LFN
    jsr CHKIN

    ldx #0
readDriveStatusLoop:
    jsr CHRIN
    cmp #$0d
    beq readDriveStatusDone
    sta driveBuf,x
    inx
    cpx #DRIVE_BUF_MAX
    bne readDriveStatusLoop

readDriveStatusDone:
    lda #0
    sta driveBuf,x

    jsr CLRCHN
    lda #DRIVE_LFN
    jsr CLOSEK

    jsr UpdateRAMLinkHintFromDriveBuf
    jsr ParseDriveTypeBuffer
    rts

ClearDriveBuffer:
    lda #0
    ldx #0
clearDriveBufLoop:
    sta driveBuf,x
    inx
    cpx #68
    bne clearDriveBufLoop
    rts

ParseDriveTypeBuffer:
    ldx #0
parseDriveLoop:
    lda driveBuf,x
    beq parseDriveUnknown
    cmp #'1'
    bne parseDriveNext

    lda driveBuf+1,x
    cmp #'5'
    bne parseDriveNext

    lda driveBuf+2,x
    cmp #'4'
    beq parseDrive1541Check
    cmp #'7'
    beq parseDrive1571Check
    cmp #'8'
    beq parseDrive1581Check
    jmp parseDriveNext

parseDrive1541Check:
    lda driveBuf+3,x
    cmp #'1'
    bne parseDriveNext
    lda #DRIVE_TYPE_1541
    rts

parseDrive1571Check:
    lda driveBuf+3,x
    cmp #'1'
    bne parseDriveNext
    lda #DRIVE_TYPE_1571
    rts

parseDrive1581Check:
    lda driveBuf+3,x
    cmp #'1'
    bne parseDriveNext
    lda #DRIVE_TYPE_1581
    rts

parseDriveNext:
    inx
    cpx #60
    bne parseDriveLoop

parseDriveUnknown:
    lda #DRIVE_TYPE_UNKNOWN
    rts

DetectGeoNeoRAM:
    lda #0
    sta geoPresent
    sta geoSizeBanks

    lda cartIoSafeMode
    beq detectGeoDoProbe

    // Super Snapshot-safe path: avoid touching $DE00/$DFFE/$DFFF.
    rts

detectGeoDoProbe:

    lda GEO_PAGE
    sta geoSavePage
    lda GEO_BANK
    sta geoSaveBank

    // Presence test: verify both page and bank switching via the $DE00 window.
    lda #0
    sta GEO_PAGE
    ldx #0
    stx GEO_BANK
    lda #$11
    sta GEO_WINDOW

    lda #0
    sta GEO_PAGE
    ldx #1
    stx GEO_BANK
    lda #$22
    sta GEO_WINDOW

    lda #1
    sta GEO_PAGE
    ldx #0
    stx GEO_BANK
    lda #$33
    sta GEO_WINDOW

    lda #0
    sta GEO_PAGE
    ldx #0
    stx GEO_BANK
    lda GEO_WINDOW
    cmp #$11
    bne geoNoDevice

    lda #0
    sta GEO_PAGE
    ldx #1
    stx GEO_BANK
    lda GEO_WINDOW
    cmp #$22
    bne geoNoDevice

    lda #1
    sta GEO_PAGE
    ldx #0
    stx GEO_BANK
    lda GEO_WINDOW
    cmp #$33
    bne geoNoDevice

    lda #1
    sta geoPresent
    jsr ProbeGeoNeoRAMSize

geoNoDevice:
    lda geoSavePage
    sta GEO_PAGE
    lda geoSaveBank
    sta GEO_BANK
    rts

// GeoRAM/NeoRAM banks are 16 KB each (64 pages x 256 bytes).
// Bank counts map to sizes like: 4=64 KB, 8=128 KB, ... 128=2 MB, 256=4 MB.
ProbeGeoNeoRAMSize:
    lda #0
    sta GEO_PAGE

    ldx #0
geoProbeWriteLoop:
    stx GEO_BANK
    txa
    eor #$69
    sta GEO_WINDOW
    inx
    bne geoProbeWriteLoop

    ldx #0
    stx GEO_BANK
    lda GEO_WINDOW
    sta geoRefVal

    lda #0
    sta geoSizeBanks

    ldx #1
geoProbeReadLoop:
    stx GEO_BANK
    lda GEO_WINDOW
    cmp geoRefVal
    bne geoProbeNext
    stx geoSizeBanks
    rts

geoProbeNext:
    inx
    bne geoProbeReadLoop
    rts

// Set cursor position using KERNAL PLOT (C clear = set; X=col, Y=row).
SetCursorPos:
    clc
    jsr PLOT
    rts

DrawColorPaletteStrip:
    lda #PALETTE_START_ROW
    sta palRow

paletteRowLoop:
    ldx #PALETTE_START_COL
paletteIndentLoop:
    lda #' '
    jsr CHROUT
    dex
    bne paletteIndentLoop

    lda #CHR_REVERSE_ON
    jsr CHROUT

    lda #0
    sta palColor

paletteColorLoop:
    lda palColor
    jsr SetTextColor

    lda #' '
    jsr CHROUT
    lda #' '
    jsr CHROUT

    inc palColor
    lda palColor
    cmp #PALETTE_COLOR_COUNT
    bne paletteColorLoop

    lda #CHR_REVERSE_OFF
    jsr CHROUT
    jsr PrintCR

    inc palRow
    lda palRow
    cmp #PALETTE_BLOCK_H
    bne paletteRowLoop

    rts

SetTextColor:
    sta COLOR_CURRENT
    rts

SetCurrentColorAndCursorBlockWhite:
    lda #COLOR_WHITE
    jsr SetTextColor

    // Read cursor position: C=1, returns X=col, Y=row
    sec
    jsr PLOT

    sty rowTmp

    lda #0
    sta offLo
    sta offHi

    // offset += row * 32
    lda rowTmp
    asl
    asl
    asl
    asl
    asl
    clc
    adc offLo
    sta offLo
    lda offHi
    adc #0
    sta offHi

    // offset += row * 8
    lda rowTmp
    asl
    asl
    asl
    clc
    adc offLo
    sta offLo
    lda offHi
    adc #0
    sta offHi

    // offset += column
    txa
    clc
    adc offLo
    sta offLo
    lda offHi
    adc #0
    sta offHi

    // Color RAM at current cursor location = white (flashing block color)
    lda #<$d800
    clc
    adc offLo
    sta ZP_PTRLO
    lda #>$d800
    adc offHi
    sta ZP_PTRHI

    lda #COLOR_WHITE
    ldy #0
    sta (ZP_PTRLO),y
    rts

PrintCR:
    lda #$0d
    jsr CHROUT
    rts

PrintString:
    // (zp),y requires a real zero-page pointer. Reuse $fb/$fc (restored at Done).
    sta ZP_PTRLO
    sty ZP_PTRHI
    ldy #0
printStringLoop:
    lda (ZP_PTRLO),y
    beq printStringDone
    jsr CHROUT
    iny
    bne printStringLoop
printStringDone:
    rts

// Measure CPU speed relative to VIC frame timing.
// Result is a coarse multiplier (cpuSpeedMeasuredX):
// 0 = unknown, 1 = stock-class, >1 = accelerated relative to stock C64 timing.
MeasureCPUSpeedRelative:
    lda #0
    sta cpuSpeedMeasuredX

    lda videoStandard
    cmp #VIDEO_PAL
    beq cpuBenchSetPAL
    cmp #VIDEO_NTSC
    beq cpuBenchSetNTSC
    rts

cpuBenchSetPAL:
    lda #<CPU_BENCH_STOCK_PAL
    sta cpuBenchBaseLo
    lda #>CPU_BENCH_STOCK_PAL
    sta cpuBenchBaseHi
    jmp cpuBenchRun

cpuBenchSetNTSC:
    lda #<CPU_BENCH_STOCK_NTSC
    sta cpuBenchBaseLo
    lda #>CPU_BENCH_STOCK_NTSC
    sta cpuBenchBaseHi

cpuBenchRun:
    php
    sei
    jsr WaitFrameStartHighBitFall

    lda #0
    sta cpuBenchCountLo
    sta cpuBenchCountHi
    sta cpuBenchPrevHigh
    lda #CPU_BENCH_FRAMES
    sta cpuBenchFramesLeft

cpuBenchOuterLoop:
    ldx #CPU_BENCH_CHUNK_LOOPS
cpuBenchChunkLoop:
    dex
    bne cpuBenchChunkLoop

    inc cpuBenchCountLo
    bne cpuBenchNoCarry
    inc cpuBenchCountHi
cpuBenchNoCarry:

    lda VIC_CTRL1
    and #$80
    cmp cpuBenchPrevHigh
    beq cpuBenchOuterLoop

    sta cpuBenchPrevHigh
    cmp #0
    bne cpuBenchOuterLoop

    dec cpuBenchFramesLeft
    bne cpuBenchOuterLoop

    plp

    lda cpuBenchCountLo
    sta cpuBenchWorkLo
    lda cpuBenchCountHi
    sta cpuBenchWorkHi

    lda #0
    sta cpuSpeedMeasuredX

cpuBenchDivLoop:
    jsr CpuBenchWorkGeBase
    bcc cpuBenchDivDone
    jsr CpuBenchWorkSubBase
    inc cpuSpeedMeasuredX
    bne cpuBenchDivLoop

cpuBenchDivDone:
    lda cpuSpeedMeasuredX
    bne cpuBenchDone
    lda cpuBenchCountLo
    ora cpuBenchCountHi
    beq cpuBenchDone
    lda #1
    sta cpuSpeedMeasuredX
cpuBenchDone:
    rts

// Wait for the VIC raster high bit ($D011 bit 7) to go 1->0 (frame start).
WaitFrameStartHighBitFall:
cpuBenchWaitHigh:
    lda VIC_CTRL1
    and #$80
    beq cpuBenchWaitHigh
cpuBenchWaitLow:
    lda VIC_CTRL1
    and #$80
    bne cpuBenchWaitLow
    rts

CpuBenchWorkGeBase:
    lda cpuBenchWorkHi
    cmp cpuBenchBaseHi
    bcc cpuBenchWorkLt
    bne cpuBenchWorkGe
    lda cpuBenchWorkLo
    cmp cpuBenchBaseLo
    bcc cpuBenchWorkLt
cpuBenchWorkGe:
    sec
    rts
cpuBenchWorkLt:
    clc
    rts

CpuBenchWorkSubBase:
    sec
    lda cpuBenchWorkLo
    sbc cpuBenchBaseLo
    sta cpuBenchWorkLo
    lda cpuBenchWorkHi
    sbc cpuBenchBaseHi
    sta cpuBenchWorkHi
    rts

PrintVideoStandard:
    lda #COLOR_YELLOW
    jsr SetTextColor
    lda #<msgVideo
    ldy #>msgVideo
    jsr PrintString

    lda videoStandard
    cmp #VIDEO_PAL
    beq printVideoPAL
    cmp #VIDEO_NTSC
    beq printVideoNTSC

    lda #COLOR_RED
    jsr SetTextColor
    lda #<msgUnknown
    ldy #>msgUnknown
    jmp printVideoValue

printVideoPAL:
    lda #COLOR_GREEN
    jsr SetTextColor
    lda #<msgPAL
    ldy #>msgPAL
    jmp printVideoValue

printVideoNTSC:
    lda #COLOR_GREEN
    jsr SetTextColor
    lda #<msgNTSC
    ldy #>msgNTSC

printVideoValue:
    jsr PrintString
    jsr PrintCR
    rts

PrintCPUSpeed:
    lda #COLOR_YELLOW
    jsr SetTextColor
    lda #<msgCpuSpeed
    ldy #>msgCpuSpeed
    jsr PrintString

    lda videoStandard
    cmp #VIDEO_PAL
    beq printCpuSpeedPAL
    cmp #VIDEO_NTSC
    beq printCpuSpeedNTSC

    lda #COLOR_RED
    jsr SetTextColor
    lda #<msgUnknown
    ldy #>msgUnknown
    jmp printCpuSpeedValue

printCpuSpeedPAL:
    lda #COLOR_GREEN
    jsr SetTextColor
    lda #<msgCpuPalClock
    ldy #>msgCpuPalClock
    jmp printCpuSpeedValue

printCpuSpeedNTSC:
    lda #COLOR_GREEN
    jsr SetTextColor
    lda #<msgCpuNtscClock
    ldy #>msgCpuNtscClock

printCpuSpeedValue:
    jsr PrintString
    lda #COLOR_YELLOW
    jsr SetTextColor
    lda #' '
    jsr CHROUT
    lda #'-'
    jsr CHROUT
    lda #' '
    jsr CHROUT
    jsr PrintCPUSpeedMeasured
    jsr PrintCR
    rts

PrintCPUSpeedMeasured:
    lda cpuSpeedMeasuredX
    bne printCpuSpeedMeasuredKnown

    lda #COLOR_RED
    jsr SetTextColor
    lda #<msgUnknown
    ldy #>msgUnknown
    jsr PrintString
    rts

printCpuSpeedMeasuredKnown:
    lda cpuSpeedMeasuredX
    cmp #8
    bcs printCpuSpeedMeasuredAccel
    cmp #2
    bcs printCpuSpeedMeasuredOverclock

    lda #COLOR_GREEN
    jsr SetTextColor
    jmp printCpuSpeedMeasuredValue

printCpuSpeedMeasuredOverclock:
    lda #COLOR_YELLOW
    jsr SetTextColor
    jmp printCpuSpeedMeasuredValue

printCpuSpeedMeasuredAccel:
    lda #COLOR_RED
    jsr SetTextColor

printCpuSpeedMeasuredValue:
    lda cpuSpeedMeasuredX
    jsr PrintByteDecimal
    lda #'X'
    jsr CHROUT
    lda #' '
    jsr CHROUT
    lda #'('
    jsr CHROUT

    lda cpuSpeedMeasuredX
    cmp #8
    bcs printCpuSpeedMeasuredClassAccel
    cmp #2
    bcs printCpuSpeedMeasuredClassOverclock
    lda #<msgCpuSpeedStock
    ldy #>msgCpuSpeedStock
    jmp printCpuSpeedMeasuredClassOut

printCpuSpeedMeasuredClassOverclock:
    lda #<msgCpuSpeedOverclock
    ldy #>msgCpuSpeedOverclock
    jmp printCpuSpeedMeasuredClassOut

printCpuSpeedMeasuredClassAccel:
    lda #<msgCpuSpeedAccel
    ldy #>msgCpuSpeedAccel

printCpuSpeedMeasuredClassOut:
    jsr PrintString
    lda #')'
    jsr CHROUT
    rts

PrintREULine:
    lda #COLOR_YELLOW
    jsr SetTextColor
    lda #<msgReuDetected
    ldy #>msgReuDetected
    jsr PrintString

    lda reuPresent
    bne printReuLinePresent

    lda #COLOR_RED
    jsr SetTextColor
    lda cartIoSafeMode
    beq printReuLineNone
    lda #<msgReuNAForSS5
    ldy #>msgReuNAForSS5
    jmp printReuLineValue
printReuLineNone:
    lda #<msgNone
    ldy #>msgNone
printReuLineValue:
    jsr PrintString
    jsr PrintCR
    rts

printReuLinePresent:
    lda #COLOR_GREEN
    jsr SetTextColor
    lda #<msgYes
    ldy #>msgYes
    jsr PrintString
    lda #' '
    jsr CHROUT
    lda #'('
    jsr CHROUT
    lda sizeBanks
    jsr SelectReuSizeString
    jsr PrintString
    lda #')'
    jsr CHROUT
    jsr PrintCR
    rts

// Input A = REU bank count alias period (0 => 256 banks / 16 MB)
// Output A/Y = pointer to size string
SelectReuSizeString:
    beq selReu16m
    cmp #2
    beq selReu128
    cmp #4
    beq selReu256
    cmp #8
    beq selReu512
    cmp #16
    beq selReu1m
    cmp #32
    beq selReu2m
    cmp #64
    beq selReu4m
    cmp #128
    beq selReu8m
    lda #<msgUnknown
    ldy #>msgUnknown
    rts
selReu16m:
    lda #<msg16m
    ldy #>msg16m
    rts
selReu8m:
    lda #<msg8m
    ldy #>msg8m
    rts
selReu4m:
    lda #<msg4m
    ldy #>msg4m
    rts
selReu2m:
    lda #<msg2m
    ldy #>msg2m
    rts
selReu1m:
    lda #<msg1m
    ldy #>msg1m
    rts
selReu512:
    lda #<msg512
    ldy #>msg512
    rts
selReu256:
    lda #<msg256
    ldy #>msg256
    rts
selReu128:
    lda #<msg128
    ldy #>msg128
    rts

PrintSIDLine:
    lda #COLOR_YELLOW
    jsr SetTextColor
    lda #<msgSidChips
    ldy #>msgSidChips
    jsr PrintString

    lda #COLOR_GREEN
    jsr SetTextColor
    lda sidCount
    jsr PrintByteDecimal

    lda #COLOR_YELLOW
    jsr SetTextColor
    lda #' '
    jsr CHROUT
    lda #' '
    jsr CHROUT
    lda #<msgSidModel
    ldy #>msgSidModel
    jsr PrintString

    lda sidModelCode
    cmp #SIDMODEL_6581
    beq printSIDLine6581
    cmp #SIDMODEL_8580
    beq printSIDLine8580

    lda #COLOR_RED
    jsr SetTextColor
    lda #<msgUnknown
    ldy #>msgUnknown
    jmp printSIDLineValue

printSIDLine6581:
    lda #COLOR_GREEN
    jsr SetTextColor
    lda #<msg6581
    ldy #>msg6581
    jmp printSIDLineValue

printSIDLine8580:
    lda #COLOR_GREEN
    jsr SetTextColor
    lda #<msg8580
    ldy #>msg8580

printSIDLineValue:
    jsr PrintString
    jsr PrintCR
    rts

PrintDrive8:
    lda #COLOR_YELLOW
    jsr SetTextColor
    lda #<msgDrive8
    ldy #>msgDrive8
    jsr PrintString
    lda drive8Type
    jsr PrintDriveTypeValue
    lda drive8Type
    cmp #DRIVE_TYPE_NONE
    beq printDrive8Done
    lda #' '
    jsr CHROUT
    lda #COLOR_YELLOW
    jsr SetTextColor
    lda #<msgStatusInline
    ldy #>msgStatusInline
    jsr PrintString
    lda drive8StatusCode
    ldx #<drive8StatusTextBuf
    ldy #>drive8StatusTextBuf
    jsr PrintDriveStatusValue
printDrive8Done:
    jsr PrintCR
    rts

PrintDrive9:
    lda #COLOR_YELLOW
    jsr SetTextColor
    lda #<msgDrive9
    ldy #>msgDrive9
    jsr PrintString
    lda drive9Type
    jsr PrintDriveTypeValue
    lda drive9Type
    cmp #DRIVE_TYPE_NONE
    beq printDrive9Done
    lda #' '
    jsr CHROUT
    lda #COLOR_YELLOW
    jsr SetTextColor
    lda #<msgStatusInline
    ldy #>msgStatusInline
    jsr PrintString
    lda drive9StatusCode
    ldx #<drive9StatusTextBuf
    ldy #>drive9StatusTextBuf
    jsr PrintDriveStatusValue
printDrive9Done:
    jsr PrintCR
    rts

PrintDriveTypeValue:
    cmp #DRIVE_TYPE_1541
    beq printDrive1541
    cmp #DRIVE_TYPE_1571
    beq printDrive1571
    cmp #DRIVE_TYPE_1581
    beq printDrive1581
    cmp #DRIVE_TYPE_NONE
    beq printDriveNone

    lda #COLOR_RED
    jsr SetTextColor
    lda #<msgUnknown
    ldy #>msgUnknown
    jsr PrintString
    rts

printDriveNone:
    lda #COLOR_RED
    jsr SetTextColor
    lda #<msgNoDrive
    ldy #>msgNoDrive
    jsr PrintString
    rts

printDrive1541:
    lda #COLOR_GREEN
    jsr SetTextColor
    lda #<msg1541
    ldy #>msg1541
    jsr PrintString
    rts

printDrive1571:
    lda #COLOR_GREEN
    jsr SetTextColor
    lda #<msg1571
    ldy #>msg1571
    jsr PrintString
    rts

printDrive1581:
    lda #COLOR_GREEN
    jsr SetTextColor
    lda #<msg1581
    ldy #>msg1581
    jsr PrintString
    rts

PrintCartridgeStatus:
    lda #COLOR_YELLOW
    jsr SetTextColor
    lda #<msgCartridge
    ldy #>msgCartridge
    jsr PrintString

    lda cartActiveMask
    bne printCartridgeActive

    lda cartIoSafeMode
    beq printCartridgeNone
    lda #COLOR_GREEN
    jsr SetTextColor
    lda #<msgCartSafeMode
    ldy #>msgCartSafeMode
    jsr PrintString
    jsr PrintCR
    rts

printCartridgeNone:
    lda #COLOR_RED
    jsr SetTextColor
    lda #<msgNoneInactive
    ldy #>msgNoneInactive
    jsr PrintString
    jsr PrintCR
    rts

printCartridgeActive:
    lda #COLOR_GREEN
    jsr SetTextColor
    lda #<msgCartActiveRomAt
    ldy #>msgCartActiveRomAt
    jsr PrintString

    lda #0
    sta cartWindowPrintCount

    lda cartActiveMask
    and #$01
    beq printCartridgeCheckA000
    lda cartWindowPrintCount
    beq printCartridge8000NoSep
    lda #','
    jsr CHROUT
printCartridge8000NoSep:
    lda #<msgAddr8000
    ldy #>msgAddr8000
    jsr PrintString
    inc cartWindowPrintCount

printCartridgeCheckA000:
    lda cartActiveMask
    and #$02
    beq printCartridgeCheckE000
    lda cartWindowPrintCount
    beq printCartridgeA000NoSep
    lda #','
    jsr CHROUT
printCartridgeA000NoSep:
    lda #<msgAddrA000
    ldy #>msgAddrA000
    jsr PrintString
    inc cartWindowPrintCount

printCartridgeCheckE000:
    lda cartActiveMask
    and #$04
    beq printCartridgeMaybeSafeTag
    lda cartWindowPrintCount
    beq printCartridgeE000NoSep
    lda #','
    jsr CHROUT
printCartridgeE000NoSep:
    lda #<msgAddrE000
    ldy #>msgAddrE000
    jsr PrintString
    inc cartWindowPrintCount

printCartridgeMaybeSafeTag:
    lda cartIoSafeMode
    beq printCartridgeDone
    lda #COLOR_YELLOW
    jsr SetTextColor
    lda #' '
    jsr CHROUT
    lda #'['
    jsr CHROUT
    lda #COLOR_GREEN
    jsr SetTextColor
    lda #<msgCartSafeTag
    ldy #>msgCartSafeTag
    jsr PrintString
    lda #COLOR_YELLOW
    jsr SetTextColor
    lda #']'
    jsr CHROUT

printCartridgeDone:
    jsr PrintCR
    rts

PrintGeoNeoRAM:
    lda #COLOR_YELLOW
    jsr SetTextColor
    lda #<msgGeoNeo
    ldy #>msgGeoNeo
    jsr PrintString

    lda geoPresent
    bne printGeoPresent

    lda #COLOR_RED
    jsr SetTextColor
    lda #<msgNo
    ldy #>msgNo
    jsr PrintString
    jsr PrintCR
    rts

printGeoPresent:
    lda #COLOR_GREEN
    jsr SetTextColor
    lda geoSizeBanks
    jsr SelectGeoSizeString
    jsr PrintString
    jsr PrintCR
    rts

// Input A = GeoRAM/NeoRAM bank alias period (16 KB banks; 0 => 256 banks / 4 MB)
// Output A/Y = pointer to size string
SelectGeoSizeString:
    beq selGeo4m
    cmp #2
    beq selGeo32
    cmp #4
    beq selGeo64
    cmp #8
    beq selGeo128
    cmp #16
    beq selGeo256
    cmp #32
    beq selGeo512
    cmp #64
    beq selGeo1m
    cmp #128
    beq selGeo2m
    lda #<msgUnknown
    ldy #>msgUnknown
    rts
selGeo4m:
    lda #<msg4m
    ldy #>msg4m
    rts
selGeo2m:
    lda #<msg2m
    ldy #>msg2m
    rts
selGeo1m:
    lda #<msg1m
    ldy #>msg1m
    rts
selGeo512:
    lda #<msg512
    ldy #>msg512
    rts
selGeo256:
    lda #<msg256
    ldy #>msg256
    rts
selGeo128:
    lda #<msg128
    ldy #>msg128
    rts
selGeo64:
    lda #<msg64
    ldy #>msg64
    rts
selGeo32:
    lda #<msg32
    ldy #>msg32
    rts

DetectDriveStatus8:
    lda #8
    ldx #<drive8StatusTextBuf
    ldy #>drive8StatusTextBuf
    jsr DetectDriveStatus
    sta drive8StatusCode
    rts

DetectDriveStatus9:
    lda #9
    ldx #<drive9StatusTextBuf
    ldy #>drive9StatusTextBuf
    jsr DetectDriveStatus
    sta drive9StatusCode
    rts

// Input: A=device number, X/Y=destination buffer pointer for parsed status text
// Output: A=status code (0..99) or sentinel DRIVE_STATUS_*
DetectDriveStatus:
    sta driveDevice
    stx statusDstLo
    sty statusDstHi
    jsr ClearDriveBuffer
    jsr ClearStatusDestBuffer

    // Open command channel 15 with empty command to read current status line.
    lda #0
    ldx #0
    ldy #0
    jsr SETNAM

    lda #DRIVE_LFN
    ldx driveDevice
    ldy #DRIVE_SEC_ADDR
    jsr SETLFS

    jsr OPENK
    bcc driveStatusOpenOk
    lda #DRIVE_STATUS_NO_DRIVE
    rts

driveStatusOpenOk:
    ldx #DRIVE_LFN
    jsr CHKIN
    bcc driveStatusChkinOk
    jsr CLRCHN
    lda #DRIVE_LFN
    jsr CLOSEK
    jsr CLRCHN
    lda #DRIVE_STATUS_UNKNOWN
    rts

driveStatusChkinOk:
    ldx #0
driveStatusReadLoop:
    jsr CHRIN
    cmp #$0d
    beq driveStatusReadDone
    sta driveBuf,x
    inx
    cpx #DRIVE_BUF_MAX
    beq driveStatusReadDone
    jsr READST
    beq driveStatusReadLoop

driveStatusReadDone:
    lda #0
    sta driveBuf,x

    jsr CLRCHN
    lda #DRIVE_LFN
    jsr CLOSEK
    jsr CLRCHN

    jsr UpdateRAMLinkHintFromDriveBuf
    jsr ParseDriveStatusBufferToDest
    rts

ClearStatusDestBuffer:
    lda statusDstLo
    sta SID_ZP_PTRLO
    lda statusDstHi
    sta SID_ZP_PTRHI
    ldy #0
    lda #0
clearStatusDestLoop:
    sta (SID_ZP_PTRLO),y
    iny
    cpy #DRIVE_STATUS_TEXT_MAX+1
    bne clearStatusDestLoop
    rts

ParseDriveStatusBufferToDest:
    lda statusDstLo
    sta SID_ZP_PTRLO
    lda statusDstHi
    sta SID_ZP_PTRHI

    lda driveBuf+0
    jsr IsAsciiDigitA
    bcc parseDriveStatusBad
    lda driveBuf+0
    sec
    sbc #'0'
    sta statusDigit0

    lda driveBuf+1
    jsr IsAsciiDigitA
    bcc parseDriveStatusBad
    lda driveBuf+1
    sec
    sbc #'0'
    sta statusDigit1

    lda driveBuf+2
    cmp #','
    bne parseDriveStatusBad

    lda statusDigit0
    asl
    sta statusMulTmp
    asl
    asl
    clc
    adc statusMulTmp
    clc
    adc statusDigit1
    sta statusCodeWork

    ldx #3
    ldy #0
parseDriveStatusTextLoop:
    lda driveBuf,x
    beq parseDriveStatusTextDone
    cmp #','
    beq parseDriveStatusTextDone
    sta (SID_ZP_PTRLO),y
    iny
    cpy #DRIVE_STATUS_TEXT_MAX
    beq parseDriveStatusTextDone
    inx
    cpx #DRIVE_BUF_MAX
    bne parseDriveStatusTextLoop

parseDriveStatusTextDone:
    lda #0
    sta (SID_ZP_PTRLO),y
    lda statusCodeWork
    rts

parseDriveStatusBad:
    lda #DRIVE_STATUS_UNKNOWN
    rts

UpdateRAMLinkHintFromDriveBuf:
    ldx #0
ramLinkHintScanLoop:
    cpx #56
    bcs ramLinkHintNotFound
    lda driveBuf,x
    beq ramLinkHintNotFound
    and #$7f
    cmp #'R'
    bne ramLinkHintNext
    lda driveBuf+1,x
    and #$7f
    cmp #'A'
    bne ramLinkHintNext
    lda driveBuf+2,x
    and #$7f
    cmp #'M'
    bne ramLinkHintNext
    lda driveBuf+3,x
    and #$7f
    cmp #'L'
    bne ramLinkHintNext
    lda driveBuf+4,x
    and #$7f
    cmp #'I'
    bne ramLinkHintNext
    lda driveBuf+5,x
    and #$7f
    cmp #'N'
    bne ramLinkHintNext
    lda driveBuf+6,x
    and #$7f
    cmp #'K'
    bne ramLinkHintNext

    lda #1
    sta ramLinkPresent
    lda #0
    sta ramLinkSizeCode
    rts

ramLinkHintNext:
    inx
    bne ramLinkHintScanLoop

ramLinkHintNotFound:
    rts

DetectRAMCart:
    lda ramProbeDone
    bne detectRamCartDone
    jsr ProbeIECForRAMExpanders
detectRamCartDone:
    rts

DetectRAMLink:
    lda ramProbeDone
    bne detectRAMLinkDone
    jsr ProbeIECForRAMExpanders
detectRAMLinkDone:
    rts

ProbeIECForRAMExpanders:
    lda #0
    sta ramCartPresent
    sta ramCartSizeCode
    sta ramLinkPresent
    sta ramLinkSizeCode

    lda drive8StatusCode
    cmp #DRIVE_STATUS_NO_DRIVE
    beq probeRamExpCheckDrive9
    lda #<drive8StatusTextBuf
    ldy #>drive8StatusTextBuf
    jsr CopyTextBufferToDriveBuf
    jsr ProbeRAMExpandersFromCurrentDriveBuf

probeRamExpCheckDrive9:
    lda drive9StatusCode
    cmp #DRIVE_STATUS_NO_DRIVE
    beq probeRamExpDone
    lda #<drive9StatusTextBuf
    ldy #>drive9StatusTextBuf
    jsr CopyTextBufferToDriveBuf
    jsr ProbeRAMExpandersFromCurrentDriveBuf

probeRamExpDone:
    lda #1
    sta ramProbeDone
    rts

// Input: A/Y = pointer to 0-terminated text buffer
// Output: driveBuf contains copied text (always NUL-terminated)
CopyTextBufferToDriveBuf:
    sta ZP_PTRLO
    sty ZP_PTRHI
    ldy #0
copyTextBufLoop:
    lda (ZP_PTRLO),y
    sta driveBuf,y
    beq copyTextBufDone
    iny
    cpy #DRIVE_BUF_MAX
    bne copyTextBufLoop
    lda #0
    sta driveBuf+DRIVE_BUF_MAX-1
copyTextBufDone:
    rts

ProbeRAMExpandersFromCurrentDriveBuf:
    lda ramLinkPresent
    beq probeFromBufCheckLinkToken
    lda ramLinkSizeCode
    bne probeFromBufCheckCart
probeFromBufCheckLinkToken:
    lda #<sigRamLink
    ldy #>sigRamLink
    jsr DriveBufContainsToken
    bcs probeFromBufFoundLink
    lda #<sigRamLinkSp
    ldy #>sigRamLinkSp
    jsr DriveBufContainsToken
    bcc probeFromBufCheckCart

probeFromBufFoundLink:
    lda #1
    sta ramLinkPresent
    jsr GuessRAMExpanderSizeFromDriveBuf
    cmp #RAMSIZE_UNKNOWN
    beq probeFromBufCheckCart
    sta ramLinkSizeCode

probeFromBufCheckCart:
    lda ramCartPresent
    beq probeFromBufCheckCartToken
    lda ramCartSizeCode
    bne probeFromBufDone
probeFromBufCheckCartToken:
    lda #<sigRamCart
    ldy #>sigRamCart
    jsr DriveBufContainsToken
    bcs probeFromBufFoundCart
    lda #<sigRamCard
    ldy #>sigRamCard
    jsr DriveBufContainsToken
    bcs probeFromBufFoundCart
    lda #<sigRamCartSp
    ldy #>sigRamCartSp
    jsr DriveBufContainsToken
    bcs probeFromBufFoundCart
    lda #<sigRamCardSp
    ldy #>sigRamCardSp
    jsr DriveBufContainsToken
    bcc probeFromBufDone

probeFromBufFoundCart:
    lda #1
    sta ramCartPresent
    jsr GuessRAMExpanderSizeFromDriveBuf
    cmp #RAMSIZE_UNKNOWN
    beq probeFromBufDone
    sta ramCartSizeCode

probeFromBufDone:
    rts

// Input: A/Y = pointer to 0-terminated uppercase token
// Output: C set if token appears as a bounded word in driveBuf.
DriveBufContainsToken:
    sta tokenPtrLo
    sty tokenPtrHi
    ldx #0

tokenScanOuterLoop:
    lda driveBuf,x
    beq tokenScanNotFound

    stx tokenOuterIdx
    cpx #0
    beq tokenScanStartBoundaryOk
    lda driveBuf-1,x
    beq tokenScanStartBoundaryOk
    jsr IsAsciiAlnumA
    bcs tokenScanNextOuter

tokenScanStartBoundaryOk:
    ldy #0
    ldx tokenOuterIdx
    stx tokenBufIdx

tokenScanInnerLoop:
    lda (tokenPtrLo),y
    beq tokenScanMatchedBody
    and #$7f
    sta tokenCmpChar

    ldx tokenBufIdx
    cpx #DRIVE_BUF_MAX
    bcs tokenScanNotFound
    lda driveBuf,x
    beq tokenScanNextOuter
    and #$7f
    cmp tokenCmpChar
    bne tokenScanNextOuter

    inc tokenBufIdx
    iny
    bne tokenScanInnerLoop

tokenScanMatchedBody:
    ldx tokenBufIdx
    cpx #DRIVE_BUF_MAX
    bcs tokenScanFound
    lda driveBuf,x
    beq tokenScanFound
    jsr IsAsciiAlnumA
    bcs tokenScanNextOuter

tokenScanNextOuter:
    ldx tokenOuterIdx
    inx
    cpx #DRIVE_BUF_MAX
    bne tokenScanOuterLoop
tokenScanNotFound:
    clc
    rts

tokenScanFound:
    sec
    rts

GuessRAMExpanderSizeFromDriveBuf:
    lda #<msg16m
    ldy #>msg16m
    jsr DriveBufContainsToken
    bcc guessRamSizeCheck8mSpace
    lda #RAMSIZE_16MB
    rts
guessRamSizeCheck8mSpace:
    lda #<msg8m
    ldy #>msg8m
    jsr DriveBufContainsToken
    bcc guessRamSizeCheck4mSpace
    lda #RAMSIZE_8MB
    rts
guessRamSizeCheck4mSpace:
    lda #<msg4m
    ldy #>msg4m
    jsr DriveBufContainsToken
    bcc guessRamSizeCheck2mSpace
    lda #RAMSIZE_4MB
    rts
guessRamSizeCheck2mSpace:
    lda #<msg2m
    ldy #>msg2m
    jsr DriveBufContainsToken
    bcc guessRamSizeCheck1mSpace
    lda #RAMSIZE_2MB
    rts
guessRamSizeCheck1mSpace:
    lda #<msg1m
    ldy #>msg1m
    jsr DriveBufContainsToken
    bcc guessRamSizeCheck512kSpace
    lda #RAMSIZE_1MB
    rts
guessRamSizeCheck512kSpace:
    lda #<msg512
    ldy #>msg512
    jsr DriveBufContainsToken
    bcc guessRamSizeCheck256kSpace
    lda #RAMSIZE_512KB
    rts
guessRamSizeCheck256kSpace:
    lda #<msg256
    ldy #>msg256
    jsr DriveBufContainsToken
    bcc guessRamSizeCheck128kSpace
    lda #RAMSIZE_256KB
    rts
guessRamSizeCheck128kSpace:
    lda #<msg128
    ldy #>msg128
    jsr DriveBufContainsToken
    bcc guessRamSizeCheck64kSpace
    lda #RAMSIZE_128KB
    rts
guessRamSizeCheck64kSpace:
    lda #<msg64
    ldy #>msg64
    jsr DriveBufContainsToken
    bcc guessRamSizeCheck32kSpace
    lda #RAMSIZE_64KB
    rts
guessRamSizeCheck32kSpace:
    lda #<msg32
    ldy #>msg32
    jsr DriveBufContainsToken
    bcc guessRamSizeCheck16mNoSpace
    lda #RAMSIZE_32KB
    rts

guessRamSizeCheck16mNoSpace:
    lda #<sig16MbNoSpace
    ldy #>sig16MbNoSpace
    jsr DriveBufContainsToken
    bcc guessRamSizeCheck8mNoSpace
    lda #RAMSIZE_16MB
    rts
guessRamSizeCheck8mNoSpace:
    lda #<sig8MbNoSpace
    ldy #>sig8MbNoSpace
    jsr DriveBufContainsToken
    bcc guessRamSizeCheck4mNoSpace
    lda #RAMSIZE_8MB
    rts
guessRamSizeCheck4mNoSpace:
    lda #<sig4MbNoSpace
    ldy #>sig4MbNoSpace
    jsr DriveBufContainsToken
    bcc guessRamSizeCheck2mNoSpace
    lda #RAMSIZE_4MB
    rts
guessRamSizeCheck2mNoSpace:
    lda #<sig2MbNoSpace
    ldy #>sig2MbNoSpace
    jsr DriveBufContainsToken
    bcc guessRamSizeCheck1mNoSpace
    lda #RAMSIZE_2MB
    rts
guessRamSizeCheck1mNoSpace:
    lda #<sig1MbNoSpace
    ldy #>sig1MbNoSpace
    jsr DriveBufContainsToken
    bcc guessRamSizeCheck512kNoSpace
    lda #RAMSIZE_1MB
    rts
guessRamSizeCheck512kNoSpace:
    lda #<sig512KbNoSpace
    ldy #>sig512KbNoSpace
    jsr DriveBufContainsToken
    bcc guessRamSizeCheck256kNoSpace
    lda #RAMSIZE_512KB
    rts
guessRamSizeCheck256kNoSpace:
    lda #<sig256KbNoSpace
    ldy #>sig256KbNoSpace
    jsr DriveBufContainsToken
    bcc guessRamSizeCheck128kNoSpace
    lda #RAMSIZE_256KB
    rts
guessRamSizeCheck128kNoSpace:
    lda #<sig128KbNoSpace
    ldy #>sig128KbNoSpace
    jsr DriveBufContainsToken
    bcc guessRamSizeCheck64kNoSpace
    lda #RAMSIZE_128KB
    rts
guessRamSizeCheck64kNoSpace:
    lda #<sig64KbNoSpace
    ldy #>sig64KbNoSpace
    jsr DriveBufContainsToken
    bcc guessRamSizeCheck32kNoSpace
    lda #RAMSIZE_64KB
    rts
guessRamSizeCheck32kNoSpace:
    lda #<sig32KbNoSpace
    ldy #>sig32KbNoSpace
    jsr DriveBufContainsToken
    bcc guessRamSizeCheck16mNoB
    lda #RAMSIZE_32KB
    rts

guessRamSizeCheck16mNoB:
    lda #<sig16MNoB
    ldy #>sig16MNoB
    jsr DriveBufContainsToken
    bcc guessRamSizeCheck8mNoB
    lda #RAMSIZE_16MB
    rts
guessRamSizeCheck8mNoB:
    lda #<sig8MNoB
    ldy #>sig8MNoB
    jsr DriveBufContainsToken
    bcc guessRamSizeCheck4mNoB
    lda #RAMSIZE_8MB
    rts
guessRamSizeCheck4mNoB:
    lda #<sig4MNoB
    ldy #>sig4MNoB
    jsr DriveBufContainsToken
    bcc guessRamSizeCheck2mNoB
    lda #RAMSIZE_4MB
    rts
guessRamSizeCheck2mNoB:
    lda #<sig2MNoB
    ldy #>sig2MNoB
    jsr DriveBufContainsToken
    bcc guessRamSizeCheck1mNoB
    lda #RAMSIZE_2MB
    rts
guessRamSizeCheck1mNoB:
    lda #<sig1MNoB
    ldy #>sig1MNoB
    jsr DriveBufContainsToken
    bcc guessRamSizeCheck512kNoB
    lda #RAMSIZE_1MB
    rts
guessRamSizeCheck512kNoB:
    lda #<sig512KNoB
    ldy #>sig512KNoB
    jsr DriveBufContainsToken
    bcc guessRamSizeCheck256kNoB
    lda #RAMSIZE_512KB
    rts
guessRamSizeCheck256kNoB:
    lda #<sig256KNoB
    ldy #>sig256KNoB
    jsr DriveBufContainsToken
    bcc guessRamSizeCheck128kNoB
    lda #RAMSIZE_256KB
    rts
guessRamSizeCheck128kNoB:
    lda #<sig128KNoB
    ldy #>sig128KNoB
    jsr DriveBufContainsToken
    bcc guessRamSizeCheck64kNoB
    lda #RAMSIZE_128KB
    rts
guessRamSizeCheck64kNoB:
    lda #<sig64KNoB
    ldy #>sig64KNoB
    jsr DriveBufContainsToken
    bcc guessRamSizeCheck32kNoB
    lda #RAMSIZE_64KB
    rts
guessRamSizeCheck32kNoB:
    lda #<sig32KNoB
    ldy #>sig32KNoB
    jsr DriveBufContainsToken
    bcc guessRamSizeUnknown
    lda #RAMSIZE_32KB
    rts

guessRamSizeUnknown:
    lda #RAMSIZE_UNKNOWN
    rts

BuildExtraRamSummary:
    lda #0
    sta extraSummaryLen
    sta extraRamAnyPresent
    sta extraRamSummaryBuf

    lda geoPresent
    beq buildExtraRamCheckRC
    lda #'G'
    jsr StartExtraRamToken
    lda #'='
    jsr AppendExtraRamSummaryChar
    lda geoSizeBanks
    jsr SelectGeoSizeString
    jsr AppendExtraRamSummaryString

buildExtraRamCheckRC:
    lda ramCartPresent
    beq buildExtraRamCheckRL
    lda #'R'
    jsr StartExtraRamToken
    lda #'C'
    jsr AppendExtraRamSummaryChar
    lda #'='
    jsr AppendExtraRamSummaryChar
    lda ramCartSizeCode
    jsr SelectRAMCartSizeString
    jsr AppendExtraRamSummaryString

buildExtraRamCheckRL:
    lda ramLinkPresent
    beq buildExtraRamDoneCheck
    lda #'R'
    jsr StartExtraRamToken
    lda #'L'
    jsr AppendExtraRamSummaryChar
    lda #'='
    jsr AppendExtraRamSummaryChar
    lda ramLinkSizeCode
    jsr SelectRAMLinkSizeString
    jsr AppendExtraRamSummaryString

buildExtraRamDoneCheck:
    lda extraRamAnyPresent
    bne buildExtraRamDone
    lda #<msgNone
    ldy #>msgNone
    jsr AppendExtraRamSummaryString

buildExtraRamDone:
    rts

StartExtraRamToken:
    pha
    lda extraRamAnyPresent
    beq startExtraRamTokenNoSpace
    lda #' '
    jsr AppendExtraRamSummaryChar
startExtraRamTokenNoSpace:
    lda #1
    sta extraRamAnyPresent
    pla
    jsr AppendExtraRamSummaryChar
    rts

AppendExtraRamSummaryString:
    sta ZP_PTRLO
    sty ZP_PTRHI
    ldy #0
appendExtraSummaryStringLoop:
    lda (ZP_PTRLO),y
    beq appendExtraSummaryStringDone
    jsr AppendExtraRamSummaryChar
    iny
    bne appendExtraSummaryStringLoop
appendExtraSummaryStringDone:
    rts

AppendExtraRamSummaryChar:
    pha
    ldx extraSummaryLen
    cpx #39
    bcs appendExtraSummaryCharNoRoom
    pla
    sta extraRamSummaryBuf,x
    inx
    stx extraSummaryLen
    lda #0
    sta extraRamSummaryBuf,x
    rts
appendExtraSummaryCharNoRoom:
    pla
    rts

SelectRAMCartSizeString:
    jmp SelectRAMSizeString

SelectRAMLinkSizeString:
    jmp SelectRAMSizeString

SelectRAMSizeString:
    cmp #RAMSIZE_32KB
    beq selectRamSize32
    cmp #RAMSIZE_64KB
    beq selectRamSize64
    cmp #RAMSIZE_128KB
    beq selectRamSize128
    cmp #RAMSIZE_256KB
    beq selectRamSize256
    cmp #RAMSIZE_512KB
    beq selectRamSize512
    cmp #RAMSIZE_1MB
    beq selectRamSize1m
    cmp #RAMSIZE_2MB
    beq selectRamSize2m
    cmp #RAMSIZE_4MB
    beq selectRamSize4m
    cmp #RAMSIZE_8MB
    beq selectRamSize8m
    cmp #RAMSIZE_16MB
    beq selectRamSize16m
    lda #<msgUnknown
    ldy #>msgUnknown
    rts
selectRamSize16m:
    lda #<msg16m
    ldy #>msg16m
    rts
selectRamSize8m:
    lda #<msg8m
    ldy #>msg8m
    rts
selectRamSize4m:
    lda #<msg4m
    ldy #>msg4m
    rts
selectRamSize2m:
    lda #<msg2m
    ldy #>msg2m
    rts
selectRamSize1m:
    lda #<msg1m
    ldy #>msg1m
    rts
selectRamSize512:
    lda #<msg512
    ldy #>msg512
    rts
selectRamSize256:
    lda #<msg256
    ldy #>msg256
    rts
selectRamSize128:
    lda #<msg128
    ldy #>msg128
    rts
selectRamSize64:
    lda #<msg64
    ldy #>msg64
    rts
selectRamSize32:
    lda #<msg32
    ldy #>msg32
    rts

DetectCartridgeStatus:
    lda #0
    sta cartActiveMask

    lda CPU_PORT
    sta cartCpuPortSave
    lda #$34
    sta CPU_PORT

    jsr ProbeCartridgeWindow8000
    bcc detectCartridgeCheckA000
    lda cartActiveMask
    ora #$01
    sta cartActiveMask

detectCartridgeCheckA000:
    jsr ProbeCartridgeWindowA000
    bcc detectCartridgeCheckE000
    lda cartActiveMask
    ora #$02
    sta cartActiveMask

detectCartridgeCheckE000:
    jsr ProbeCartridgeWindowE000
    bcc detectCartridgeStatusDone
    lda cartActiveMask
    ora #$04
    sta cartActiveMask

detectCartridgeStatusDone:
    lda cartCpuPortSave
    sta CPU_PORT
    rts

ProbeCartridgeWindow8000:
    lda $8000
    sta cartProbeOrig
    eor #$ff
    sta $8000
    lda $8000
    cmp cartProbeOrig
    bne probeCart8000NoRom
    lda cartProbeOrig
    sta $8000
    sec
    rts
probeCart8000NoRom:
    lda cartProbeOrig
    sta $8000
    clc
    rts

ProbeCartridgeWindowA000:
    lda $a000
    sta cartProbeOrig
    eor #$ff
    sta $a000
    lda $a000
    cmp cartProbeOrig
    bne probeCartA000NoRom
    lda cartProbeOrig
    sta $a000
    sec
    rts
probeCartA000NoRom:
    lda cartProbeOrig
    sta $a000
    clc
    rts

ProbeCartridgeWindowE000:
    lda $e000
    sta cartProbeOrig
    eor #$ff
    sta $e000
    lda $e000
    cmp cartProbeOrig
    bne probeCartE000NoRom
    lda cartProbeOrig
    sta $e000
    sec
    rts
probeCartE000NoRom:
    lda cartProbeOrig
    sta $e000
    clc
    rts

DetectROMInfo:
    lda CPU_PORT
    sta cpuPortSave
    lda #$37
    sta CPU_PORT
    jsr DetectBasicROM
    jsr DetectKernalROM
    lda cpuPortSave
    sta CPU_PORT
    rts

DetectBasicROM:
    lda #BASICROM_CUSTOM
    sta basicRomCode

    lda $a004
    cmp #'C'
    bne detectBasicDone
    lda $a005
    cmp #'B'
    bne detectBasicDone
    lda $a006
    cmp #'M'
    bne detectBasicDone
    lda $a007
    cmp #'B'
    bne detectBasicDone
    lda $a008
    cmp #'A'
    bne detectBasicDone
    lda $a009
    cmp #'S'
    bne detectBasicDone
    lda $a00a
    cmp #'I'
    bne detectBasicDone
    lda $a00b
    cmp #'C'
    bne detectBasicDone

    lda #BASICROM_STOCK_V2
    sta basicRomCode

detectBasicDone:
    rts

DetectKernalROM:
    jsr KernalContainsJiffyDOS
    bcc detectKernalCheckStock
    lda #KERNALROM_JIFFY
    sta kernalRomCode
    rts

detectKernalCheckStock:
    jsr IsStockC64Kernal
    bcc detectKernalCustom
    lda #KERNALROM_STOCK
    sta kernalRomCode
    rts

detectKernalCustom:
    lda #KERNALROM_CUSTOM
    sta kernalRomCode
    rts

KernalContainsJiffyDOS:
    lda #<$e000
    sta SID_ZP_PTRLO
    lda #>$e000
    sta SID_ZP_PTRHI

kernalJiffyScanLoop:
    lda SID_ZP_PTRHI
    cmp #$ff
    bne kernalJiffyTryMatch
    lda SID_ZP_PTRLO
    cmp #$f9
    bcs kernalJiffyNotFound

kernalJiffyTryMatch:
    ldy #0
kernalJiffyMatchLoop:
    lda (SID_ZP_PTRLO),y
    and #$7f
    cmp sigJiffyDOS,y
    bne kernalJiffyAdvance
    iny
    cpy #8
    bne kernalJiffyMatchLoop
    sec
    rts

kernalJiffyAdvance:
    inc SID_ZP_PTRLO
    bne kernalJiffyScanLoop
    inc SID_ZP_PTRHI
    bne kernalJiffyScanLoop

kernalJiffyNotFound:
    clc
    rts

IsStockC64Kernal:
    lda $e000
    cmp #$85
    bne stockKernalNo
    lda $e001
    cmp #$56
    bne stockKernalNo
    lda $e002
    cmp #$20
    bne stockKernalNo
    lda $e003
    cmp #$0f
    bne stockKernalNo
    lda $e004
    cmp #$bc
    bne stockKernalNo
    lda $e005
    cmp #$a5
    bne stockKernalNo
    lda $e006
    cmp #$61
    bne stockKernalNo
    lda $e007
    cmp #$c9
    bne stockKernalNo

    lda $fd84
    cmp #$d0
    bne stockKernalNo
    lda $fd85
    cmp #$e8
    beq stockKernalMidOk
    cmp #$e6
    bne stockKernalNo
stockKernalMidOk:
    lda $fd86
    cmp #$f0
    bne stockKernalNo
    lda $fd87
    cmp #$e4
    bne stockKernalNo

    lda $fff0
    cmp #$4c
    bne stockKernalNo
    lda $fff1
    cmp #$0a
    bne stockKernalNo
    lda $fff2
    cmp #$e5
    bne stockKernalNo
    lda $fff3
    cmp #$4c
    bne stockKernalNo
    lda $fff4
    cmp #$00
    bne stockKernalNo
    lda $fff5
    cmp #$e5
    bne stockKernalNo

    sec
    rts

stockKernalNo:
    clc
    rts

DetectMachineModeAndModel:
    lda #MACHMODE_C64
    sta machineModeCode
    lda #MACHMODEL_UNKNOWN
    sta machineModelCode

    lda basicRomCode
    cmp #BASICROM_STOCK_V70
    bne detectMachineMaybeC64
    lda #MACHMODE_C128
    sta machineModeCode
    lda #MACHMODEL_C128
    sta machineModelCode
    rts

detectMachineMaybeC64:
    lda sidModelCode
    cmp #SIDMODEL_6581
    beq detectMachineC64
    cmp #SIDMODEL_8580
    beq detectMachineC64C
    rts

detectMachineC64:
    lda #MACHMODEL_C64
    sta machineModelCode
    rts

detectMachineC64C:
    lda #MACHMODEL_C64C
    sta machineModelCode
    rts

DetectRTCAnySource:
    lda #0
    sta rtcFound
    sta rtcTimeLen
    sta rtcSourceCode
    sta rtcMmioBaseLo
    sta rtcMmioBaseHi

    jsr DetectCustomIECRTC
    lda rtcFound
    beq detectRtcAnyTryMmio
    lda #RTC_SOURCE_IEC
    sta rtcSourceCode
    rts

detectRtcAnyTryMmio:
    jsr DetectMMIORTC
    rts

DetectCustomIECRTC:
    lda #0
    sta rtcFound
    sta rtcTimeLen
    lda #RTC_SCAN_FIRST_DEV
    sta rtcScanDev

detectRtcScanLoop:
    lda rtcScanDev
    jsr TryCustomIECRTCDevice
    bcc detectRtcNextDev
    lda #1
    sta rtcFound
    lda rtcScanDev
    sta rtcDevice
    rts

detectRtcNextDev:
    inc rtcScanDev
    lda rtcScanDev
    cmp #RTC_SCAN_LAST_DEV+1
    bne detectRtcScanLoop
    rts

// Input A = IEC device number. Returns C set if valid RTC time string was read.
TryCustomIECRTCDevice:
    sta rtcTryDev

    ldx #0
clearRtcBufLoop:
    lda #0
    sta rtcTimeBuf,x
    inx
    cpx #RTC_BUF_MAX+1
    bne clearRtcBufLoop
    lda #0
    sta rtcTimeLen

    lda #RTC_LFN
    ldx rtcTryDev
    ldy #RTC_SA
    jsr SETLFS

    lda #0
    ldx #0
    ldy #0
    jsr SETNAM

    jsr OPENK
    bcc rtcOpenOk
    clc
    rts

rtcOpenOk:
    ldx #RTC_LFN
    jsr CHKOUT
    bcc rtcChkoutOk
    jsr CloseRTCLfn
    clc
    rts

rtcChkoutOk:
    lda #RTC_CMD1
    jsr CHROUT
    lda #RTC_CMD2
    jsr CHROUT
    jsr CLRCHN

    ldx #RTC_LFN
    jsr CHKIN
    bcc rtcChkinOk
    jsr CloseRTCLfn
    clc
    rts

rtcChkinOk:
    ldx #0
rtcReadLoop:
    jsr CHRIN
    cmp #$0d
    beq rtcReadDone
    sta rtcTimeBuf,x
    inx
    cpx #RTC_BUF_MAX
    beq rtcReadDone
    jsr READST
    beq rtcReadLoop

rtcReadDone:
    lda #0
    sta rtcTimeBuf,x
    stx rtcTimeLen
    jsr CloseRTCLfn

    jsr ValidateRTCTimeString
    rts

CloseRTCLfn:
    jsr CLRCHN
    lda #RTC_LFN
    jsr CLOSEK
    jsr CLRCHN
    rts

ValidateRTCTimeString:
    lda rtcTimeLen
    cmp #19
    bcc rtcInvalid

    lda rtcTimeBuf+4
    cmp #'/'
    bne rtcInvalid
    lda rtcTimeBuf+7
    cmp #'/'
    bne rtcInvalid
    lda rtcTimeBuf+10
    cmp #' '
    bne rtcInvalid
    lda rtcTimeBuf+13
    cmp #':'
    bne rtcInvalid
    lda rtcTimeBuf+16
    cmp #':'
    bne rtcInvalid

    jmp rtcDigitsCheck

rtcInvalid:
    clc
    rts

rtcDigitsCheck:
    lda rtcTimeBuf+0
    jsr IsAsciiDigitA
    bcc rtcInvalid
    lda rtcTimeBuf+1
    jsr IsAsciiDigitA
    bcc rtcInvalid
    lda rtcTimeBuf+2
    jsr IsAsciiDigitA
    bcc rtcInvalid
    lda rtcTimeBuf+3
    jsr IsAsciiDigitA
    bcc rtcInvalid
    lda rtcTimeBuf+5
    jsr IsAsciiDigitA
    bcc rtcInvalid
    lda rtcTimeBuf+6
    jsr IsAsciiDigitA
    bcc rtcInvalid
    lda rtcTimeBuf+8
    jsr IsAsciiDigitA
    bcc rtcInvalid
    lda rtcTimeBuf+9
    jsr IsAsciiDigitA
    bcc rtcInvalid
    lda rtcTimeBuf+11
    jsr IsAsciiDigitA
    bcc rtcInvalid
    lda rtcTimeBuf+12
    jsr IsAsciiDigitA
    bcc rtcInvalid
    lda rtcTimeBuf+14
    jsr IsAsciiDigitA
    bcc rtcInvalid
    lda rtcTimeBuf+15
    jsr IsAsciiDigitA
    bcc rtcInvalid
    lda rtcTimeBuf+17
    jsr IsAsciiDigitA
    bcc rtcInvalid
    lda rtcTimeBuf+18
    jsr IsAsciiDigitA
    bcc rtcInvalid

    sec
    rts

DetectMMIORTC:
    ldx #0
detectMmioRtcLoop:
    lda rtcMmioProbeTableLo,x
    sta SID_ZP_PTRLO
    lda rtcMmioProbeTableHi,x
    sta SID_ZP_PTRHI

    jsr ShouldSkipRTCMMIOProbeAtPtr
    bcs detectMmioRtcNext

    jsr ProbeDS12C887AtPtr
    bcc detectMmioRtcNext

    lda #1
    sta rtcFound
    lda #RTC_SOURCE_MMIO
    sta rtcSourceCode
    lda SID_ZP_PTRLO
    sta rtcMmioBaseLo
    lda SID_ZP_PTRHI
    sta rtcMmioBaseHi
    rts

detectMmioRtcNext:
    inx
    cpx #RTC_MMIO_PROBE_COUNT
    bne detectMmioRtcLoop
    rts

// Input: candidate MMIO base in SID_ZP_PTRLO/SID_ZP_PTRHI
// Output: C set = skip probe, C clear = safe to probe
ShouldSkipRTCMMIOProbeAtPtr:
    lda SID_ZP_PTRLO
    bne rtcMmioSkipNo

    lda cartIoSafeMode
    beq rtcMmioSkipCartCheckDone

    // Never probe DS12C887 MMIO in cartridge I/O space.
    lda SID_ZP_PTRHI
    cmp #$df
    beq rtcMmioSkipYes
    cmp #$de
    beq rtcMmioSkipYes

rtcMmioSkipCartCheckDone:

    lda SID_ZP_PTRHI
    cmp #$df
    beq rtcMmioCheckDF
    cmp #$de
    beq rtcMmioCheckDE
    cmp #$d7
    beq rtcMmioCheckD7
    cmp #$d6
    beq rtcMmioCheckD6
    cmp #$d5
    beq rtcMmioCheckD5
    bne rtcMmioSkipNo

rtcMmioCheckDF:
    lda reuPresent
    bne rtcMmioSkipYes
    lda sidAtDF00
    bne rtcMmioSkipYes
    clc
    rts

rtcMmioCheckDE:
    lda geoPresent
    bne rtcMmioSkipYes
    lda sidAtDE00
    bne rtcMmioSkipYes
    clc
    rts

rtcMmioCheckD7:
    lda sidAtD700
    bne rtcMmioSkipYes
    clc
    rts

rtcMmioCheckD6:
    lda sidAtD600
    bne rtcMmioSkipYes
    clc
    rts

rtcMmioCheckD5:
    lda sidAtD500
    bne rtcMmioSkipYes
rtcMmioSkipNo:
    clc
    rts

rtcMmioSkipYes:
    sec
    rts

// Input: DS12C887-compatible MMIO base in SID_ZP_PTRLO/SID_ZP_PTRHI
// Output: C set = valid RTC snapshot formatted into rtcTimeBuf
ProbeDS12C887AtPtr:
    ldy #RTCREG_REGA
    lda (SID_ZP_PTRLO),y
    sta rtcRegA

    ldy #RTCREG_REGB
    lda (SID_ZP_PTRLO),y
    sta rtcRegB

    ldy #RTCREG_REGC
    lda (SID_ZP_PTRLO),y
    sta rtcRegC

    ldy #RTCREG_REGD
    lda (SID_ZP_PTRLO),y
    sta rtcRegD

    lda rtcRegA
    and #$80
    bne probeDs12Fail          // update-in-progress
    lda rtcRegD
    and #$80
    beq probeDs12Fail          // VRT invalid

    ldy #RTCREG_SEC
    lda (SID_ZP_PTRLO),y
    sta rtcRawSec
    ldy #RTCREG_MIN
    lda (SID_ZP_PTRLO),y
    sta rtcRawMin
    ldy #RTCREG_HOUR
    lda (SID_ZP_PTRLO),y
    sta rtcRawHour
    ldy #RTCREG_DOW
    lda (SID_ZP_PTRLO),y
    sta rtcRawDow
    ldy #RTCREG_DOM
    lda (SID_ZP_PTRLO),y
    sta rtcRawDom
    ldy #RTCREG_MON
    lda (SID_ZP_PTRLO),y
    sta rtcRawMon
    ldy #RTCREG_YEAR
    lda (SID_ZP_PTRLO),y
    sta rtcRawYear

    jsr ReadDS12C887TimeToBuffer
    rts

probeDs12Fail:
    clc
    rts

// Decode, validate, and format "20YY/MM/DD HH:MM:SS" from raw DS12 snapshot.
ReadDS12C887TimeToBuffer:
    lda rtcRawSec
    jsr RTCDecodeFieldA
    bcc ds12ReadInvalid
    cmp #60
    bcs ds12ReadInvalid
    sta rtcDecSec

    lda rtcRawMin
    jsr RTCDecodeFieldA
    bcc ds12ReadInvalid
    cmp #60
    bcs ds12ReadInvalid
    sta rtcDecMin

    lda rtcRawHour
    jsr RTCDecodeHourA
    bcc ds12ReadInvalid
    sta rtcDecHour

    lda rtcRawDow
    jsr RTCDecodeFieldA
    bcc ds12ReadInvalid
    cmp #1
    bcc ds12ReadInvalid
    cmp #8
    bcs ds12ReadInvalid

    lda rtcRawDom
    jsr RTCDecodeFieldA
    bcc ds12ReadInvalid
    cmp #1
    bcc ds12ReadInvalid
    cmp #32
    bcs ds12ReadInvalid
    sta rtcDecDom

    lda rtcRawMon
    jsr RTCDecodeFieldA
    bcc ds12ReadInvalid
    cmp #1
    bcc ds12ReadInvalid
    cmp #13
    bcs ds12ReadInvalid
    sta rtcDecMon

    lda rtcRawYear
    jsr RTCDecodeFieldA
    bcc ds12ReadInvalid
    cmp #100
    bcs ds12ReadInvalid
    sta rtcDecYear

    jmp ds12FormatTime

ds12ReadInvalid:
    clc
    rts

ds12FormatTime:
    lda #'2'
    sta rtcTimeBuf+0
    lda #'0'
    sta rtcTimeBuf+1
    lda rtcDecYear
    ldy #2
    jsr RTCBufStore2Digits
    lda #'/'
    sta rtcTimeBuf+4
    lda rtcDecMon
    ldy #5
    jsr RTCBufStore2Digits
    lda #'/'
    sta rtcTimeBuf+7
    lda rtcDecDom
    ldy #8
    jsr RTCBufStore2Digits
    lda #' '
    sta rtcTimeBuf+10
    lda rtcDecHour
    ldy #11
    jsr RTCBufStore2Digits
    lda #':'
    sta rtcTimeBuf+13
    lda rtcDecMin
    ldy #14
    jsr RTCBufStore2Digits
    lda #':'
    sta rtcTimeBuf+16
    lda rtcDecSec
    ldy #17
    jsr RTCBufStore2Digits
    lda #0
    sta rtcTimeBuf+19
    lda #19
    sta rtcTimeLen
    sec
    rts

// Input A = raw DS12 field, uses Reg B bit2 (DM) for BCD/binary mode.
// Output A = decoded value, C set if valid decode.
RTCDecodeFieldA:
    sta rtcConvRaw
    lda rtcRegB
    and #$04
    bne rtcDecodeFieldBinary

    lda rtcConvRaw
    and #$0f
    cmp #10
    bcs rtcDecodeFieldFail
    sta rtcConvOnes

    lda rtcConvRaw
    lsr
    lsr
    lsr
    lsr
    cmp #10
    bcs rtcDecodeFieldFail
    sta rtcConvTens

    asl
    sta rtcConvTmp
    asl
    asl
    clc
    adc rtcConvTmp
    clc
    adc rtcConvOnes
    sec
    rts

rtcDecodeFieldBinary:
    lda rtcConvRaw
    sec
    rts

rtcDecodeFieldFail:
    clc
    rts

// Input A = raw hour field. Output A = 24-hour value (0..23), C set if valid.
RTCDecodeHourA:
    sta rtcConvRaw
    lda rtcRegB
    and #$02
    bne rtcDecodeHour24

    lda rtcConvRaw
    and #$80
    sta rtcHourPm
    lda rtcConvRaw
    and #$7f
    jsr RTCDecodeFieldA
    bcc rtcDecodeHourFail
    cmp #1
    bcc rtcDecodeHourFail
    cmp #13
    bcs rtcDecodeHourFail
    sta rtcHourTmp

    lda rtcHourPm
    beq rtcDecodeHourAM

    lda rtcHourTmp
    cmp #12
    beq rtcDecodeHourOk
    clc
    adc #12
    sec
    rts

rtcDecodeHourAM:
    lda rtcHourTmp
    cmp #12
    bne rtcDecodeHourOk
    lda #0

rtcDecodeHourOk:
    sec
    rts

rtcDecodeHour24:
    lda rtcConvRaw
    jsr RTCDecodeFieldA
    bcc rtcDecodeHourFail
    cmp #24
    bcs rtcDecodeHourFail
    sec
    rts

rtcDecodeHourFail:
    clc
    rts

// Input: A=0..99, Y=rtcTimeBuf offset
RTCBufStore2Digits:
    sta numWork
    ldx #0
rtcBuf2Loop:
    lda numWork
    cmp #10
    bcc rtcBuf2Done
    sec
    sbc #10
    sta numWork
    inx
    bne rtcBuf2Loop
rtcBuf2Done:
    sta numOnes
    txa
    clc
    adc #'0'
    sta rtcTimeBuf,y
    iny
    lda numOnes
    clc
    adc #'0'
    sta rtcTimeBuf,y
    sec
    rts

PrintDriveStatus8:
    lda #COLOR_YELLOW
    jsr SetTextColor
    lda #<msgStatus8
    ldy #>msgStatus8
    jsr PrintString
    lda drive8StatusCode
    ldx #<drive8StatusTextBuf
    ldy #>drive8StatusTextBuf
    jsr PrintDriveStatusValue
    jsr PrintCR
    rts

PrintDriveStatus9:
    lda #COLOR_YELLOW
    jsr SetTextColor
    lda #<msgStatus9
    ldy #>msgStatus9
    jsr PrintString
    lda drive9StatusCode
    ldx #<drive9StatusTextBuf
    ldy #>drive9StatusTextBuf
    jsr PrintDriveStatusValue
    jsr PrintCR
    rts

// Input: A=status code or sentinel, X/Y=pointer to parsed status text
PrintDriveStatusValue:
    sta statusCodeWork
    stx statusDstLo
    sty statusDstHi

    lda statusCodeWork
    cmp #DRIVE_STATUS_NO_DRIVE
    beq printDriveStatusNoDrive
    cmp #DRIVE_STATUS_UNKNOWN
    beq printDriveStatusUnknown

    lda #COLOR_GREEN
    jsr SetTextColor
    lda statusCodeWork
    jsr PrintByteAs2Digits
    lda #' '
    jsr CHROUT
    lda statusDstLo
    ldy statusDstHi
    jsr PrintString
    rts

printDriveStatusNoDrive:
    lda #COLOR_RED
    jsr SetTextColor
    lda #<msgNoDrive
    ldy #>msgNoDrive
    jsr PrintString
    rts

printDriveStatusUnknown:
    lda #COLOR_RED
    jsr SetTextColor
    lda #<msgUnknown
    ldy #>msgUnknown
    jsr PrintString
    rts

PrintExtraRAMSummary:
    lda #COLOR_YELLOW
    jsr SetTextColor
    lda #<msgExtraRam
    ldy #>msgExtraRam
    jsr PrintString

    lda extraRamAnyPresent
    beq printExtraRamNone

    lda #COLOR_GREEN
    jsr SetTextColor
    lda #<extraRamSummaryBuf
    ldy #>extraRamSummaryBuf
    jsr PrintString
    jsr PrintCR
    rts

printExtraRamNone:
    lda #COLOR_RED
    jsr SetTextColor
    lda #<extraRamSummaryBuf
    ldy #>extraRamSummaryBuf
    jsr PrintString
    jsr PrintCR
    rts

PrintMachineSection:
    // Combined MODE/MODEL line.
    lda #COLOR_YELLOW
    jsr SetTextColor
    lda #<msgMode
    ldy #>msgMode
    jsr PrintString

    lda machineModeCode
    cmp #MACHMODE_C64
    beq printMachineModeC64
    cmp #MACHMODE_C128
    beq printMachineModeC128
    lda #COLOR_RED
    jsr SetTextColor
    lda #<msgUnknown
    ldy #>msgUnknown
    jmp printMachineModeOut

printMachineModeC64:
    lda #COLOR_GREEN
    jsr SetTextColor
    lda #<msgC64Mode
    ldy #>msgC64Mode
    jmp printMachineModeOut

printMachineModeC128:
    lda #COLOR_GREEN
    jsr SetTextColor
    lda #<msgC128Mode
    ldy #>msgC128Mode

printMachineModeOut:
    jsr PrintString
    lda #COLOR_YELLOW
    jsr SetTextColor
    lda #' '
    jsr CHROUT
    lda #' '
    jsr CHROUT
    lda #<msgModel
    ldy #>msgModel
    jsr PrintString

    lda machineModelCode
    cmp #MACHMODEL_C64
    beq printMachineModelC64
    cmp #MACHMODEL_C64C
    beq printMachineModelC64C
    cmp #MACHMODEL_C128
    beq printMachineModelC128
    lda #COLOR_RED
    jsr SetTextColor
    lda #<msgUnknown
    ldy #>msgUnknown
    jmp printMachineModelOut

printMachineModelC64:
    lda #COLOR_GREEN
    jsr SetTextColor
    lda #<msgC64
    ldy #>msgC64
    jmp printMachineModelOut

printMachineModelC64C:
    lda #COLOR_GREEN
    jsr SetTextColor
    lda #<msgC64C
    ldy #>msgC64C
    jmp printMachineModelOut

printMachineModelC128:
    lda #COLOR_GREEN
    jsr SetTextColor
    lda #<msgC128
    ldy #>msgC128

printMachineModelOut:
    jsr PrintString
    jsr PrintCR
    rts

PrintROMSection:
    // BASIC line
    lda #COLOR_YELLOW
    jsr SetTextColor
    lda #<msgBasic
    ldy #>msgBasic
    jsr PrintString

    lda basicRomCode
    cmp #BASICROM_STOCK_V2
    beq printBasicStockV2
    cmp #BASICROM_STOCK_V70
    beq printBasicStockV70
    cmp #BASICROM_CUSTOM
    beq printBasicCustom
    lda #COLOR_RED
    jsr SetTextColor
    lda #<msgUnknown
    ldy #>msgUnknown
    jmp printBasicOut

printBasicStockV2:
    lda #COLOR_GREEN
    jsr SetTextColor
    lda #<msgStockV2
    ldy #>msgStockV2
    jmp printBasicOut

printBasicStockV70:
    lda #COLOR_GREEN
    jsr SetTextColor
    lda #<msgStockV70
    ldy #>msgStockV70
    jmp printBasicOut

printBasicCustom:
    lda #COLOR_RED
    jsr SetTextColor
    lda #<msgCustom
    ldy #>msgCustom

printBasicOut:
    jsr PrintString
    jsr PrintCR

    // KERNAL line
    lda #COLOR_YELLOW
    jsr SetTextColor
    lda #<msgKernal
    ldy #>msgKernal
    jsr PrintString

    lda kernalRomCode
    cmp #KERNALROM_STOCK
    beq printKernalStock
    cmp #KERNALROM_JIFFY
    beq printKernalJiffy
    cmp #KERNALROM_CUSTOM
    beq printKernalCustom
    lda #COLOR_RED
    jsr SetTextColor
    lda #<msgUnknown
    ldy #>msgUnknown
    jmp printKernalOut

printKernalStock:
    lda #COLOR_GREEN
    jsr SetTextColor
    lda #<msgStock
    ldy #>msgStock
    jmp printKernalOut

printKernalJiffy:
    lda #COLOR_GREEN
    jsr SetTextColor
    lda #<msgJiffyDOS
    ldy #>msgJiffyDOS
    jmp printKernalOut

printKernalCustom:
    lda #COLOR_RED
    jsr SetTextColor
    lda #<msgCustom
    ldy #>msgCustom

printKernalOut:
    jsr PrintString
    jsr PrintCR
    rts

PrintRTCSection:
    lda #COLOR_YELLOW
    jsr SetTextColor
    lda #<msgRTC
    ldy #>msgRTC
    jsr PrintString

    lda rtcFound
    bne printRtcFound

    lda #COLOR_RED
    jsr SetTextColor
    lda #<msgNotFound
    ldy #>msgNotFound
    jsr PrintString
    jsr PrintCR
    rts

printRtcFound:
    lda #COLOR_GREEN
    jsr SetTextColor
    lda rtcSourceCode
    cmp #RTC_SOURCE_MMIO
    beq printRtcFoundMmio

    lda #<msgFoundIecDev
    ldy #>msgFoundIecDev
    jsr PrintString
    lda rtcDevice
    jsr PrintByteDecimal
    jmp printRtcFoundLineDone

printRtcFoundMmio:
    lda #<msgFoundMMIO
    ldy #>msgFoundMMIO
    jsr PrintString
    lda #'$'
    jsr CHROUT
    lda rtcMmioBaseHi
    jsr PrintByteHex
    lda rtcMmioBaseLo
    jsr PrintByteHex

printRtcFoundLineDone:
    jsr PrintCR

    lda #COLOR_YELLOW
    jsr SetTextColor
    lda #<msgTime
    ldy #>msgTime
    jsr PrintString

    lda #COLOR_GREEN
    jsr SetTextColor
    lda #<rtcTimeBuf
    ldy #>rtcTimeBuf
    jsr PrintString
    jsr PrintCR
    rts

PrintByteAs2Digits:
    sta numWork
    ldx #0
print2DigitsLoop:
    lda numWork
    cmp #10
    bcc print2DigitsDone
    sec
    sbc #10
    sta numWork
    inx
    bne print2DigitsLoop
print2DigitsDone:
    sta numOnes
    txa
    clc
    adc #'0'
    jsr CHROUT
    lda numOnes
    clc
    adc #'0'
    jsr CHROUT
    rts

PrintByteDecimal:
    sta numWork
    ldx #0
printDecLoop:
    lda numWork
    cmp #10
    bcc printDecDone
    sec
    sbc #10
    sta numWork
    inx
    bne printDecLoop
printDecDone:
    cpx #0
    beq printDecOnesOnly
    txa
    clc
    adc #'0'
    jsr CHROUT
printDecOnesOnly:
    lda numWork
    clc
    adc #'0'
    jsr CHROUT
    rts

PrintByteHex:
    pha
    lsr
    lsr
    lsr
    lsr
    jsr PrintHexNibbleA
    pla
    and #$0f
    jsr PrintHexNibbleA
    rts

PrintHexNibbleA:
    and #$0f
    cmp #10
    bcc printHexDigit09
    clc
    adc #('A' - 10)
    jsr CHROUT
    rts
printHexDigit09:
    clc
    adc #'0'
    jsr CHROUT
    rts

IsAsciiDigitA:
    cmp #'0'
    bcc isAsciiDigitNo
    cmp #'9'+1
    bcs isAsciiDigitNo
    sec
    rts
isAsciiDigitNo:
    clc
    rts

// C set for [0-9A-Z] after PETSCII high-bit masking; C clear otherwise.
IsAsciiAlnumA:
    and #$7f
    cmp #'0'
    bcc isAsciiAlnumNo
    cmp #'9'+1
    bcc isAsciiAlnumYes
    cmp #'A'
    bcc isAsciiAlnumNo
    cmp #'Z'+1
    bcs isAsciiAlnumNo
isAsciiAlnumYes:
    sec
    rts
isAsciiAlnumNo:
    clc
    rts

rowTmp:        .byte 0
offLo:         .byte 0
offHi:         .byte 0
saveFB:        .byte 0
saveFC:        .byte 0
saveFD:        .byte 0
saveFE:        .byte 0
buf:           .byte 0
refVal:        .byte 0
sizeBanks:     .byte 0
reuPresent:    .byte 0
videoStandard: .byte 0
videoMaxLow:   .byte 0
cpuSpeedMeasuredX: .byte 0
cpuBenchCountLo: .byte 0
cpuBenchCountHi: .byte 0
cpuBenchBaseLo:  .byte 0
cpuBenchBaseHi:  .byte 0
cpuBenchWorkLo:  .byte 0
cpuBenchWorkHi:  .byte 0
cpuBenchPrevHigh: .byte 0
cpuBenchFramesLeft: .byte 0
sidCount:      .byte 0
sidModelCode:  .byte 0
sidModelVotes6581: .byte 0
sidModelVotes8580: .byte 0
sidModelSamplesLeft: .byte 0
sidProbeModelVotes6581: .byte 0
sidProbeModelVotes8580: .byte 0
sidProbeModelSamplesLeft: .byte 0
sidSample0:    .byte 0
sidSample1:    .byte 0
sidSample2:    .byte 0
sidSample3:    .byte 0
sidBase0:      .byte 0
sidBase1:      .byte 0
sidBase2:      .byte 0
sidDelay:      .byte 0
sidD4xxFound:  .byte 0
sidAtD500:     .byte 0
sidAtD600:     .byte 0
sidAtD700:     .byte 0
sidAtDE00:     .byte 0
sidAtDF00:     .byte 0
driveDevice:   .byte 0
drive8Type:    .byte 0
drive9Type:    .byte 0
geoPresent:    .byte 0
geoSizeBanks:  .byte 0
geoSavePage:   .byte 0
geoSaveBank:   .byte 0
geoRefVal:     .byte 0
ramCartPresent: .byte 0
ramCartSizeCode: .byte 0
ramLinkPresent: .byte 0
ramLinkSizeCode: .byte 0
ramProbeDone:  .byte 0
ramProbeDev:   .byte 0
drive8StatusCode: .byte DRIVE_STATUS_UNKNOWN
drive9StatusCode: .byte DRIVE_STATUS_UNKNOWN
statusDstLo:    .byte 0
statusDstHi:    .byte 0
statusDigit0:   .byte 0
statusDigit1:   .byte 0
statusMulTmp:   .byte 0
statusCodeWork: .byte 0
tokenPtrLo:     .byte 0
tokenPtrHi:     .byte 0
tokenOuterIdx:  .byte 0
tokenBufIdx:    .byte 0
tokenCmpChar:   .byte 0
extraSummaryLen: .byte 0
extraRamAnyPresent: .byte 0
rtcFound:      .byte 0
rtcSourceCode: .byte 0
rtcDevice:     .byte 0
rtcMmioBaseLo: .byte 0
rtcMmioBaseHi: .byte 0
rtcTimeLen:    .byte 0
rtcScanDev:    .byte 0
rtcTryDev:     .byte 0
rtcRegA:       .byte 0
rtcRegB:       .byte 0
rtcRegC:       .byte 0
rtcRegD:       .byte 0
rtcRawSec:     .byte 0
rtcRawMin:     .byte 0
rtcRawHour:    .byte 0
rtcRawDow:     .byte 0
rtcRawDom:     .byte 0
rtcRawMon:     .byte 0
rtcRawYear:    .byte 0
rtcDecSec:     .byte 0
rtcDecMin:     .byte 0
rtcDecHour:    .byte 0
rtcDecDom:     .byte 0
rtcDecMon:     .byte 0
rtcDecYear:    .byte 0
rtcConvRaw:    .byte 0
rtcConvTmp:    .byte 0
rtcConvOnes:   .byte 0
rtcConvTens:   .byte 0
rtcHourPm:     .byte 0
rtcHourTmp:    .byte 0
palRow:        .byte 0
palColor:      .byte 0
basicRomCode:  .byte 0
kernalRomCode: .byte 0
machineModeCode: .byte 0
machineModelCode: .byte 0
cpuPortSave:   .byte 0
cartIoSafeMode: .byte 0
cartCpuPortSave: .byte 0
cartActiveMask: .byte 0
cartProbeOrig: .byte 0
cartWindowPrintCount: .byte 0
numWork:       .byte 0
numOnes:       .byte 0

drive8StatusTextBuf:
    .fill DRIVE_STATUS_TEXT_MAX+1, 0
drive9StatusTextBuf:
    .fill DRIVE_STATUS_TEXT_MAX+1, 0
extraRamSummaryBuf:
    .fill 40, 0
rtcTimeBuf:
    .fill RTC_BUF_MAX+1, 0

sidProbeTableLo:
    .byte <$d420, <$d440, <$d460, <$d480, <$d500, <$d600, <$d700, <$de00, <$df00
sidProbeTableHi:
    .byte >$d420, >$d440, >$d460, >$d480, >$d500, >$d600, >$d700, >$de00, >$df00

rtcMmioProbeTableLo:
    .byte <$de00, <$d500, <$d600, <$d700, <$df00
rtcMmioProbeTableHi:
    .byte >$de00, >$d500, >$d600, >$d700, >$df00

cmdDriveInit:
    .text "UI"

driveBuf:
    .fill 68, 0

msgVideo:
    .text "VIDEO: "
    .byte 0
msgPAL:
    .text "PAL"
    .byte 0
msgNTSC:
    .text "NTSC"
    .byte 0
msgCpuSpeed:
    .text "CPU SPEED: "
    .byte 0
msgCpuPalClock:
    .text "0.985 MHZ"
    .byte 0
msgCpuNtscClock:
    .text "1.023 MHZ"
    .byte 0
msgCpuSpeedMeasured:
    .text "CPU SPEED MEAS: "
    .byte 0
msgCpuSpeedStock:
    .text "STOCK"
    .byte 0
msgCpuSpeedOverclock:
    .text "OVERCLOCKED"
    .byte 0
msgCpuSpeedAccel:
    .text "ACCEL / SUPERCPU?"
    .byte 0

msgReuDetected:
    .text "REU: "
    .byte 0
msgYes:
    .text "YES"
    .byte 0
msgNo:
    .text "NO"
    .byte 0
msgReuNAForSS5:
    .text "N/A SUPER SNAPSHOT DETECTED"
    .byte 0

msgSidChips:
    .text "SID CHIPS: "
    .byte 0
msgSidModel:
    .text "SID MODEL: "
    .byte 0
msg6581:
    .text "6581"
    .byte 0
msg8580:
    .text "8580"
    .byte 0

msgDrive8:
    .text "DRIVE 8: "
    .byte 0
msgDrive9:
    .text "DRIVE 9: "
    .byte 0
msgNoDrive:
    .text "NO DRIVE"
    .byte 0
msg1541:
    .text "1541"
    .byte 0
msg1571:
    .text "1571"
    .byte 0
msg1581:
    .text "1581"
    .byte 0
msgStatus8:
    .text "STATUS 8: "
    .byte 0
msgStatus9:
    .text "STATUS 9: "
    .byte 0
msgStatusInline:
    .text "STATUS: "
    .byte 0

msgGeoNeo:
    .text "GEORAM/NEORAM: "
    .byte 0
msgExtraRam:
    .text "EXTRA RAM: "
    .byte 0
msgNone:
    .text "NONE"
    .byte 0

msgMode:
    .text "MODE: "
    .byte 0
msgModel:
    .text "MODEL: "
    .byte 0
msgC64Mode:
    .text "C64 MODE"
    .byte 0
msgC128Mode:
    .text "C128 MODE"
    .byte 0
msgC64:
    .text "C64"
    .byte 0
msgC64C:
    .text "C64C"
    .byte 0
msgC128:
    .text "C128"
    .byte 0

msgBasic:
    .text "BASIC: "
    .byte 0
msgKernal:
    .text "KERNAL: "
    .byte 0
msgStock:
    .text "STOCK"
    .byte 0
msgStockV2:
    .text "STOCK V2"
    .byte 0
msgStockV70:
    .text "STOCK V7.0"
    .byte 0
msgCustom:
    .text "CUSTOM"
    .byte 0
msgJiffyDOS:
    .text "JIFFYDOS"
    .byte 0

msgRTC:
    .text "RTC: "
    .byte 0
msgTime:
    .text "TIME: "
    .byte 0
msgFoundIecDev:
    .text "FOUND IEC DEV "
    .byte 0
msgFoundMMIO:
    .text "FOUND MMIO "
    .byte 0
msgFoundDev:
    .text "FOUND DEV "
    .byte 0
msgNotFound:
    .text "NOT FOUND"
    .byte 0
msgCartridge:
    .text "CARTRIDGE: "
    .byte 0
msgNoneInactive:
    .text "NONE/INACTIVE"
    .byte 0
msgCartSafeMode:
    .text "SAFE MODE (SUPER SNAPSHOT)"
    .byte 0
msgCartActiveRomAt:
    .text "ACTIVE ROM @ "
    .byte 0
msgAddr8000:
    .text "$8000"
    .byte 0
msgAddrA000:
    .text "$A000"
    .byte 0
msgAddrE000:
    .text "$E000"
    .byte 0
msgCartSafeTag:
    .text "SAFE"
    .byte 0

msg32:
    .text "32 KB"
    .byte 0
msg64:
    .text "64 KB"
    .byte 0
msg128:
    .text "128 KB"
    .byte 0
msg256:
    .text "256 KB"
    .byte 0
msg512:
    .text "512 KB"
    .byte 0
msg1m:
    .text "1 MB"
    .byte 0
msg2m:
    .text "2 MB"
    .byte 0
msg4m:
    .text "4 MB"
    .byte 0
msg8m:
    .text "8 MB"
    .byte 0
msg16m:
    .text "16 MB"
    .byte 0
msgUnknown:
    .text "UNKNOWN"
    .byte 0
sigRamLink:
    .text "RAMLINK"
    .byte 0
sigRamLinkSp:
    .text "RAM LINK"
    .byte 0
sigRamCart:
    .text "RAMCART"
    .byte 0
sigRamCartSp:
    .text "RAM CART"
    .byte 0
sigRamCard:
    .text "RAMCARD"
    .byte 0
sigRamCardSp:
    .text "RAM CARD"
    .byte 0
sig16MbNoSpace:
    .text "16MB"
    .byte 0
sig8MbNoSpace:
    .text "8MB"
    .byte 0
sig4MbNoSpace:
    .text "4MB"
    .byte 0
sig2MbNoSpace:
    .text "2MB"
    .byte 0
sig1MbNoSpace:
    .text "1MB"
    .byte 0
sig512KbNoSpace:
    .text "512KB"
    .byte 0
sig256KbNoSpace:
    .text "256KB"
    .byte 0
sig128KbNoSpace:
    .text "128KB"
    .byte 0
sig64KbNoSpace:
    .text "64KB"
    .byte 0
sig32KbNoSpace:
    .text "32KB"
    .byte 0
sig16MNoB:
    .text "16M"
    .byte 0
sig8MNoB:
    .text "8M"
    .byte 0
sig4MNoB:
    .text "4M"
    .byte 0
sig2MNoB:
    .text "2M"
    .byte 0
sig1MNoB:
    .text "1M"
    .byte 0
sig512KNoB:
    .text "512K"
    .byte 0
sig256KNoB:
    .text "256K"
    .byte 0
sig128KNoB:
    .text "128K"
    .byte 0
sig64KNoB:
    .text "64K"
    .byte 0
sig32KNoB:
    .text "32K"
    .byte 0

sigJiffyDOS:
    .text "JIFFYDOS"
