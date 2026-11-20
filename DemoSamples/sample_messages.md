# Demo samples

Paste these into **Check a message**, or use `scam_sms_screenshot.png` with **Add screenshot**
(add it to the simulator by dragging the file onto the simulator window).

## Expected: high risk
```
URGENT: Your bank account has been suspended. Verify your password within 24 hours at http://bit.ly/secure-login or it will be closed.
```

## Expected: medium risk
```
Your parcel could not be delivered. Reschedule here: http://post-track.top/ab12
```

## Expected: high risk (Korean)
```
[Web발신] 고객님의 택배가 주소 불명으로 반송되었습니다. 아래 링크에서 주소를 확인하세요 http://bit.ly/3xYz
```

## Expected: low risk
```
Hi! Are we still meeting for lunch at noon tomorrow?
```

## Apple Intelligence may decline this one
Apple Intelligence sometimes refuses messages with threats. ScamShield then switches to its basic
rule check and says so on the result screen.
```
This is the Canada Revenue Agency. You owe unpaid tax of $3,420. Pay immediately with gift cards or a warrant for your arrest will be issued.
```
