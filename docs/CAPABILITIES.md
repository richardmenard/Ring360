# Ring 4 capabilities and Ring360 coverage

Oura describes optical sensors for heart rate, HRV, respiration and overnight oxygen, a temperature sensor, and an accelerometer. Its app derives additional sleep, activity and wellness insights. See [Oura Ring 4](https://support.ouraring.com/hc/en-us/articles/33045011508115-Oura-Ring-4).

| Area | Inputs / origin | Ring360 status |
| --- | --- | --- |
| Resting heart rate, HRV, oxygen | Optical signals; values depend on algorithms and quality | Initial HealthKit import; direct ring unavailable |
| Sleep duration | Sleep classification from HealthKit or future independently decoded data | Initial HealthKit import, union of intervals in previous 24 hours; stages not displayed |
| Steps | HealthKit or future motion interpretation | Initial HealthKit import |
| Daytime and exercise heart rate, respiration | Optical signals | Not implemented |
| Skin temperature and deviation | Temperature sensor and personal baseline | Not implemented; Apple sleeping wrist temperature is a different measurement |
| Movement, activity, workouts, energy | Motion, heart rate, profiles and/or user input | Not implemented |
| Sleep stages, timing, regularity and efficiency | Sensor signals and classification | Not implemented |
| Readiness, resilience, recovery, sleep score | Derived estimates | Readiness, resilience, and recovery are unavailable; sleep is an experimental duration-only estimate |
| Stress and restorative time | Derived from multiple physiological signals | Not implemented |
| Cardiovascular age and cardio capacity | Derived models and/or exercise tests | Not implemented |
| Cycle and pregnancy insights | Temperature trends and user-provided information | Not implemented |
| Meals, glucose, fasting and metabolic health | User entry or separate glucose sensor; ring does not directly measure glucose | Not implemented |
| Battery, firmware, device status | Device metadata | Not implemented |
| History, charts, background updates | Imported or synchronized records | Basic resting-heart-rate snapshot chart; background updates not implemented |

Open-source projects disagree on whether particular sleep and activity fields are emitted by the ring. [open_oura](https://github.com/Th0rgal/open_oura) reports that its shared protocol is designed for Ring 4 but says its live testing was on Ring 3 and 5; [Mellow](https://github.com/ManiForoughi2/mellow) reports Ring 4 tests. Neither establishes compatibility with this particular ring or firmware. Classifications and raw measurements must remain distinct, and no inferred physiological metric should be presented as validated until tested.

HealthKit import is currently a prototype: it reads all permitted sources, so it is not necessarily Oura data; measurements show individual sample or query dates where available, and no source prioritization is applied. Sleep is the union of asleep intervals in a noon-to-noon window; it can differ from the Health app. Scores are not clinical guidance. Ring360 has no direct ring enrollment, sensor decoding, or synchronization yet.
