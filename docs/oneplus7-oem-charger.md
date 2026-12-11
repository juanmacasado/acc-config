# OnePlus 7: OnePlus charger stops during fast charging

| | |
| --- | --- |
| Status | Open |
| Observed | 2026-12-11, once |
| Affected | OnePlus 7 with the OnePlus charger and cable |
| Workaround | Use the everyday charger, or a standard USB cable |

## Observed behaviour

The battery was at 73% and 25 °C.

| Time | Event |
| --- | --- |
| 0 s | OnePlus charger connected |
| +2 s | Fast-charging negotiation starts |
| +4 s | Last message from the charger; negotiation never completes |
| +21 s | Power is lost, about 17 s after fast charging starts |
| +28 s | ACC applies the 1,250 mA limit, with no power present |

The phone did not charge again until it was connected to a computer, where it charged normally.

## Analysis

**The cause has not been established.** The 80% stop, temperature and the current limit are ruled out; the limit was applied after power had been lost. Remaining candidates:

- ACC raises the input limit to 5 A on plug-in, which coincided with the negotiation.
- A cable or charger fault.
- The charger being unplugged at that moment.

**The current limit cannot be guaranteed.** The current reading freezes during fast charging (it repeated `-1355`), so neither ACC nor a log can tell how much current is flowing.

**Fast charging cannot be blocked cleanly.** The only control found on this kernel is `/proc/charger/hmac`. When set to `0`, the driver treats the battery as non-genuine and limits it to 512 mA and 3.98 V, which would prevent it from reaching 80%.

> [!WARNING]
> Do not use the `hmac` control. Its effects were determined from the kernel source and the device's configured values, not by testing it.

## Workaround

- Use the everyday charger, or the OnePlus charger with a **standard USB cable**. Fast charging should not start without the OnePlus cable; this is still to be confirmed.
- At 5 V the limit holds: across 8 charging sessions and about 1,400 samples, only 2 exceeded 1,250 mA.

## Next steps

- [ ] Charge for 2 minutes below 75% using the OnePlus charger and a standard cable, then review the ACC log.
- [ ] Test charging at 9 V.
