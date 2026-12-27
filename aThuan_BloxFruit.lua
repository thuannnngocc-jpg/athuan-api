--[[
    aThuan BloxFruit - Key Gate v12 (TÍCH HỢP OVERLAY)
    - Nền galaxy thiên hà sao rơi (particle)
    - Check key qua keys.json trên GitHub
    - Key đúng -> load script gốc (nokey) + TỰ ĐỘNG ĐÈ "Teddy Hub" -> "aThuan BloxFruit" + avatar
    - Tự destroy bảng "KEY SYSTEM" nếu script gốc có (quét PlayerGui 60s)
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

local CONFIG = {
    KeysUrl = "https://raw.githubusercontent.com/thuannnngocc-jpg/hotrokeotam/main/keys.json",
    Source = "https://raw.githubusercontent.com/kazzzmo/Bloxfruitsnokey/refs/heads/main/teddyhubNew.lua",
    GateTitle = "aThuan BloxFruit",
    AccentColor = Color3.fromRGB(138, 43, 226),
    GetKeyUrl = "https://fnote.net/notes/Anr60P",
    DiscordUrl = "https://discord.gg/D4BPqVbrnm",
}

-- Avatar aThuan (base64 PNG 64x64) - thay cho avatar Teddy
local AVATAR_B64 = "iVBORw0KGgoAAAANSUhEUgAAAEAAAABACAYAAACqaXHeAAAbFklEQVR42q2bSYyl13Xff+fc+31vqLGrR/YgiqIokRIjWtZg0bYs2RFiwzEcJHGCOEGQ2Issvck+EeJskl1W2RkJbMQBkkU8xIEd24lkw7bkgdZEyqRINtkku6qra37TN9xzsrjfe/WqJ5JGCii87nrTHc495///n/+VZ7/8qw4OZmAO7ogI7g4A0j0Cgp7+HZDu0e95nbsjCCD5swAXFu91ATPL/w4BwbsPOf1xye8Pbvkpd5D8qTr/ZvP8LwG6Mbs76iCSXyOan1bP73UcF0NMEFFiEAUz3OdPn53c/INYmra43/OX+SLI0oosppLHZ/PXdJMLmv9gIb9GrFsyuomwWCydT7qbxGLOp6u1eJyPYz4UMT87ocWg8+bEpSEuJiBLkwn37Mz8zctr4Pc86vKiqeTdwxEJOdjyMi7eJAiCIth8iZe+TBe77F3UiOSNUZbGsZinnNk0vy+0TjfVHaI6mBtOtwMiiHMm1Je/4f4D0O1GniN+T/SkxWJK3ijNzwUURzBdjCqvTBfqLgIC6svrLosjhoIJqM2P3PJQ/f7I9aWl8LyoqkKc7796/kC5J1oeFAAPjv8HR1qw0ydcBBenMqE1pacJVQPXB3xr/n9SkO75fEwcSd0i3Hc83/9PxLsPFUHdlibx6Kmffvf8vJ0mofmx9G4HpTtdTqIy5UPFAVuh4bvVBrNUEDCSO44gOj85no+KKKKOudKmQEFLECf5PXnqnoi9P4Lv2SR3MM854HQb5yFm77py7o4CPYGeOgGo3KmS5cPkjqSABQXya9sEP7b6Ov/yA3/MxcEBv7nzNP/u1hepJaCSE5+4kFOFozgmytgK1mXK+bJh1BZM2khJQny+sO/zp6tSiyT41/lRdwpxViRxiYZVhD0R9jVSJaMW69ZTF+E/oOEfnftLPlDuUtWJLxXf4L/qs3zHrtOXabdMXfIVp7bAwBv++YUX+Inzr3Oh17BdD/gPb3ySPz2+RpQG97/GFJYSVVzkyi5TPzRsfDkROSpGIbDixjlp2NRETIGmC+VEToDiuRI4zkQL/uzwCjfad2gNvn5ynXdsnSBgUiwyqbhROVzSY/7NE1/l8xdv5hG3icthyi9eepN/Mf0nvN2sEySBBNzfbxDkOUd5r8luKU2ptxQ4PXeGUtO3hmHMUXGcnIkUBClwc5I6buAYCeFXquf5g3c2aKcnvHHteSahR1AneUA8AQ3mypqP+fcf+m0+c+E2deojGCE5bYpcK3b5kZXX+OWD7ydq25W6958QBYhKh9S6anBv8ljeeRdywnRHBQbeMvBEEAgqrImx2cKJRab4Ej4JQImQmPiAlyfn8COnuVAQvIEgqAqIUogybpxfuPgXfObcGzTNCoU0i3GpKh6Eq+WIqAmxhGk4i17fbeJzvOPzHOAZbswrpSyDhXlWdkHMcUkIEEisScOGJAaaCK6UQVkLMEiJIBHRAnHQ0QlpPIXpmLI1ZHQI9Rh98esdLlYIASkC036Pv3Njm5+78Cc0qSAwA0I3rpR/RSi8zfvu1mGH9zBxPwVH2qHF+H7C5fSwZNAQ1ViVho1CiSGXsGFUhq3TbxLtyS714QnMpkQ3VAKIYMlR7VF2yMgQpEnYrCHtH7MS3+TwinChP8M14MkR8YzjzUASlQcMfQBUf7844CEZwDs0Jd3xyuGVMUMGTcK+R/pm0LRs4kSEkpZiNKXemeHTiogisY/ECKIknBALQjd4t4S64gk8GP3Y49dvf5S/OrzEP3v2Fl965g6h30DKtR9zqGG7XuuGHx4JiMTP0gXccZUF3I7vVi20WwQR6zJ0Dh13Z0zJLVdGqeJaU7EqDU1jtJMZsUm0RQ+XiEqJdbQsCqCh4wuOWMBay5wBSEARS16aXeZffW2T33l9l5999hafvLFLLKcgiTdHF/mj2Q1UjeTFotTKQwBQ3sTuiLt3pCnv7Hs6AvNEOU8cSGYOtSgNgSkFk/0xm+2YXlBag1CU0IaM5Drm5RLALS9mx5EzolUk5EE5TotSiOGhx+/cucrXvrLBD1ze4/PXdliLI35t/AO8tnaDkimuisL7LoP3HIEHY10VQb1jVOKoJzTIAvYa5FJ3Z5e7dw+YxEC/DCQPNKZ5YsSOenqGxBrAJJMvXY5NIWiAJCRrscYRh2EZmLHB722v8ZV3LqLtCROZEZ/dJW2dR1KTP3cO45cJ0xIkZ4noewf9kQU3e6+JUDMx8YCQwYdv78LOPiIllfY5SZGJBVyUoAFVzb8IZTA2VktEDbOczTUEBGhbYrVVFWDJwihyxkWESK9GJG4TltcIhr4i9/Ejo8h9DETjPDXwgLvC0e6aGZ05pgIvn+A3tlDQ4HHoitXCh06a5tEPR2hIaC9AlFlNKpxz8cipYSIY97ygcsFj1++xOh4xuu39nhrf0Yo19AQSQJ4wNUBxcvzMDvCXvw28olPw6CHpbojRSzI3cNwgfipOBMXAkcHhWRBFk7rnyC4a+bggEfBRyN0+zYRQUKBEDvmBsmEenKXqxuB53/4ac5fOM+ff+stvvn6PlLEMwyyScJTV9b4hX/8Oa5f2qKqGvbvHvLHf/k9/vvvv8z+1Cl6Je6CqHTnvaDpbyDjPeqXXyJ+/G+ARBIJkZyzgnfhjy0WQpZPXHco4vsDjt0Zshbf3kZmCeIKSlicsNac0k74hz/+DF94/jkuXn0MDZHve/YJfvE//i92DhrKUkmeK0xqG564conHb1wmJaEXCtbXa/7ul76fjz11g3/7S1/l7kmiKArMcgSoRqILTW8T2T+kvn2beO066uk9Q3qTDPLUBAw/Q4rnAqb7qViZw0twDcjxMeHwCNECQomFkOUuAtFG/Pzf+yw/81M/ynCwyqxJVLWxvjrk/MYKllrEOp3AMv/bP5kyGU0QTxzuH1JViaNxwzMfvsrP/fSnaVODm+IumAoeFAkRDX2QHrx9G5tNEM1sslM4FuO+Fyy5sBCBoncvliVCkUu0n1WFJDN0rEXu7CJJoCzwkEMziDKbTfmxT17lRz77LAcnI9yc6u6U8cTY2T3g5HhCCEquH4q5E4Lw3TcO+aX/8ScIQi/2+Mnnn+Tc5hq1OT/0ySf58O+9wivvTBj2CkzApAPtbkjRR8cj7O4e9vg1JDkuktUtPyvgutyvOMZ3y5xJz9BA4smIOD7BQoFrkYESOTdEb3n2o9eREJAQmFXG1/78Ff7oL1/h4GTCJEXKGDHPCzAXVSaV8et/cBNToTfos30047NPX2cwXGHYiwwHq5hNaUXPHGIRR7REJCK7e3D1CqIZW9iCQTxawovujnkGuep2VplzR6xTXTrVSU4O0abFiz4ugnjMkrcYRVDGs8Qrr++wfzThxVd2+MZ332J/XNNaIIawUIFzPGUdOASlPyhZX19jc3ODynvc2q3o94Rp1XB7b0QRAmagoplgQYa0GhGN+MkIG0+R9TWwJlerhfghZ9HyHCO4PzwJLs6NdM0EF6Rp4eR4wQWWhWcBWi144eW7HI+NqknsnbQUq5sMqBiNp1kqE0OaKY9fu8CsMm7vTbCyRNpANakZbAlXLqwS+wWTpuLbr9xm/7ghhIh7pxYveHYEEiIBaY12PIbNTUJqgFyqgz8iEwrEBUy978yfIkJzxzWgTUOYzjoaOm9epFwiXXEK3rg9ZX3DWF/psb5esj+qGc9qWsmcXYgINbdvvYVLD4vrJAu4RqYp8a1Xd3jpjT2KqFQzo54ZMZQZlUqgxTtcYB2UVkRyuDeHx7Sbm0gRCBpwt5zwuj7GKTHys42R+0HDKfZPCGgguRGqKd6kBZgIy6XRAwgcniS+9o1b9MtI1bTMmgQSQQKo5IrT22CUBhlJatERbMVDj6BKa0Y9SwRz1opI6QXaNZJqN2oStYN7QtwRM4IEuLOLHR+Szm9hV68RegFDOuZpi9BfVpEfegSsy6SkhB8dIAdHhPEYaxPmoOYQyBPvYGjhQhDB6sS4qrIiHHpzBWEp/zoSYjeGTtaV3ChBu56dKGXj9JNQSv5bPrNOQEkY7aKz1JU7BK9bbGebuq7w69coV1ceDYXznmSu70sSs4jgbaK9e5fyzi5FndA2IRZwb0EN0wyPFShF6EskiIAEGhdm3vVb53qCGaq50xfbBm8ntHFIq30gol23SDtZ3bWb4Dx8BQKek7VoV+ZaAgnFMC3wGBASOhrRnhwTi0goizNgbq51PBoJqpBmE/TuHrFpcA+4FhiOJsOt7ZqbjmqgECWEQFABT6R0Ongl124RCMkomiN6kx1Km9KEHpUOaHWdqtjAY6/bhICKktQxzz2CRU3vIliFvADS5O6rCqK5SoSU8PEUVhqIsevO+FI/Mv83PrJ5MJkQZlPMHCXiGjEc84R6g1iDa7lQyeaNVlk0MBNhrtl5S9FO6VcHDJpjgjc4zqCd4Rzhfofj/lWO1j4AqqgLaF6A2p1oCelwfXLyuacleE2PlppIkoCoQIJgTjuaYFvtg8r/Eg5Al56ys7XSEpIM96zEqivmBUad5eg0htDHKTBxzDKOaMVptavZcyJtsFptM2iOQGJeKKMrjVkai25o6KEY3ilIYk6LkIIjtJgZrQmKEdOElTiijC27swga5x1FklsW4jtKfm+n+CwbfCD1FTQWS8BBFnAyJVgfGmZjTlIfD4HkkZqEumNiJOm6+jLvuEZUIuLKBso5VQoRVkKghzKTlr8KBcdzcUPmBotc9lqMrMoJQqJgTGH7fPhaYjwz3h4rodDFJmo3Q+kVD9/+h+eATIKkKDodbe6syB9am1Ko8cz1yDduHjJJBaJ9WrHORZLxs6pmXZFc7ob9dX4sVHyk7HM+CtGdniiqWTv4Zd3keziFe1er8/mXrsvsKXeNijQh1nd54krLjz63yX/7wwNaAsHJjNEdWidoJBRxbkh49wXwM711x4sC0YyysgiSKazHwN2R8InHetwYTvnfLx0ySmtE+rQSMQn5F+s2MkdD6m/xqaLmQ9oy63YXhEDLrFewz2ruUIujpC7RCW6Zr6q39GxErz3gxoWGf/D5c0xr451jJSiY1zkDeUJo0LJANXTUT3JJusf1ckYSC+Q6zhzp9Uro95G2yYMwwwyiBA5myvbejJ/81BZ//5PGY/GIXjph4DOipwyX3bEkpJSbGvvS43d1g9ojq+IMEDb6gWGvxx+Fy7zqkdLSGTuGd0m08Cmr6YAN2+X7bjT87Bcv8MyNAd/bnnBShU5U9g4YOaaga0MkPLp3EOdnXDOj6bpEXYIoCmxrC+4eotZ2ro2Ys7EqL29XKAV/89NXeOzSMf/3mzO+u9OikqiD0VKSBNw0M0Ax/kAGiBpfCIktb2lDjxfSkN9o+9RpincujdxYzlWkn1rK+ojLwymf/eiQH352kwvnAgfHFa9ut5hHChy3HDWeGqTXQ89t4m45K8xJmGeVaE4B4jxJiclZECRZMvGtc6RBiVQzPGYKqhgalO3DlsOTluvn1/jUxwY8ceWEr3/nmK+/esytkynjtiCFHhaGGeq6Mxbl/3iPb0vDZtGjmii7CUY0GTNI5vAiRmxm9G3GRlnzzJPKD378Mk89sUYPp/HEze2K777V0guRQKL1rFe6t8RLl9HB4IzOsZwNpYvy+CjhyM2w4QC5cpHw2huoJkTyeSuDcly1vLY74YNPXiJpwZWrPX764gaf+dgJL71+wkvvzHj1zpQ70zFTL0haYBppEHaSstN4jiaz3POzFjUj0rASa66uGE9fC3z8yXN85IPnWR2W1G0iWUWqjb94eUzVFmwMe8w6pNnMKmRliF68eM/kH5zrY+5JdZ3XeWtiESZQEmivXIadXbRKFEHpx0hfhVj1ubkzoW4bymGBhQIp+tx4Yo3r12Z8bjTmzs6YN7Yr3tyreeewYn8iHFdQtWGB8ApxBj1jrQfnBoEr55Qbl1b44NUhly6s0R8OMFHaeXM2KJPxjO29Cf1+STmIXNraYvv2XSb1jKpXkhSinWW13CsJiJz6Ax7qEehAytyTdH5rg/VByfHeLhIi+8czqmlDf0Wz2U27dnh/lfX+ChvnE099ZEYzq5mdVJxMZowmxmTa0rYZIvfLwGBYMBj2GAxLhsOCXq+HFD1MFLdMKpRMy91bmromuXWKVCJooNeLTKeCNU0WR8o+Yd4IeUgkxCV4fMrOlmQOU/DRFKlmEEsGvUAMDm64QmNG21Fk7drodH4fF0U04P1AKIesrRmrZPqaZahOuFLBVU8bnZ3+n5NyjkRVyRBYBJJQRmejn/BDo6pqTm7fJqXc+EyppZqOiesbEGQuCj1AGVvKAfc2EeZyVc6qjtEQpGD3zj69mIUET0YvJNB2rhzk3qFp5/UDupKYhcpMm7PnYEls7JKeLel96kvF0Lu2WucHMDN6ZcmHN1teeHvEyDdJTUVjGY67BlziWRPnssW30z/kUc3ReTtNHVK/nxNKO6ERxVunp8KKz3hspSGqQLLOB3jq+tSuf7jk7l2WW+8xHgjyAKehSIa3czOk4iQMDfD4lQHrL+7zziRQhOxPSm1LM7hIGKwsXKqPwgGLvsB92nlnmnID1tdozl+kqSpSPaZtpxxXI4Y65fFLQ6IKZgmbk6l5P2F+vKzrzogt/fqpvVRYssB6ltmwzq5n3e5bRodYbp6aceHcGhfXA5PpiMl0wqyaUvUGhEuXGawO87LLA1yPdtrviA8KjbN9daOMBdUTTzIbz7DjuwR1pk3NcCWxtVrQpoZkiWABV+s4QBZSkXBqTPC5LjTvz/s9xks7ZaWnNvCsA3gOb7NESglzIxbw1AfP84fhPJPUYMWAuLFFb3UF1djZ885IIQs3jch78AnmRGEEN4rVFfzjT9PcepM0OsBEOVqrmdUtXtekaoZpyCxSdSnrJO434N5Lz/yhhpy5jd/NMG+wtoY2kRqnntXsxXXih55ihQY8doLt3MtydoHd7/+uKISuU2MPOSOZBZaArK3iT38EaY2eKm/Xx3xr9CLXpxO0LAgxEHWAiSAhZ3fxLhmKdJZ8EO1gN9p5fjrHsp9KsjJndZ3OkFLCmoTVM1I1IU1rbu+3fNsuYyErTaYJt5jbZw+wzp5Rvuc+wflmPAozyfyYeg5fidna2vbW+J/Tx/nYwas8O5hhkxn4FlYOCYUhIWb31z2mek/3h3dnyDl9rXt2sScjpQZrW5iNCZMd+rMjwuyIV8eP8ZZuZom0S8AL3/V7dIxE5NQnqMi7v1dO/f9JA+uDiifL77DROMmG0J7HBx8i9S+hRQSP2RVC6BJct/mLw7mcc9Jid8wS5ik/1hOoRvTGN5HqLUgTNFR87vyYX9v7BLu+ShBI3nV8ya7092Kcju5+elbcH+QXO1shXDvLmqKp5ecv/ymPbezRyArBp1Dt4fUuVj1Ls3o9u8M0EjR2WV47onX/sZ9bbtzajD7NaNopTO5Szm6hza1clwunTSXPrW/zxfF3+ZXp51jpco2Qafh7NUu+b6dxPgTGzALPhVt8duUtTAeZTs8redpDj/+M2XRMu3qdUA5QzQaKuSy+MF4sVwEHt0RKDZ5aqqqiGe+wWd2iCDtQGq6dpyM4lM7nBy/x65PnqKX4/2CSeoDv3rruryx06By9TXI+3b/JStnQ0DvtEnXqs9gJcvQCR/sn+PoH6fd7BI1oiBA0mybvMWAmNyy10NbMqprR/h3W29coVo6QUhYt8fm7jMjjgyO2wpg37TyFdqq03I/8HnQUsh7gGbEtxPaH+AUX0Fag9UC0hqeKnXwDy9tOijo1WIgIhYwY336B7Zs7DC98kNWVNfp9RYuys9J2JMWzkpPMGNWJg3HF+O6brEy/x8VrnnOJRHBD3bqbBELTQk8atvyE17hI2Vk9ZBkAPQLnAMTQ7bI/8Pw/oFJ7Z41r20yZ25pRo5QhgiV6ZV4lM8McCsbcfecmv/HigGpoXFkPrPZLhmVBWShBAu5O1TrHs4bdScWbxy3Pp1+5vEJEkqSB9RqzGFa91FNjKZGWRizesjx4SF1OKa30s+t8q7syrskwEUVWG4aLu4NdB9ypr3cXVCyZsbJ8Qm/a5d5frhN8obQU9q6YVhavskkuaFxu9ngqycX+OPDAfXhDN0WJFS526t6Bu9kS47h3nBQXuXyUZ9L433Or1aIOEGdZlbiQagnRjsY8pu7H+DF/QLWTmgUtCwJsUBFH3GNxnMv8v6+gN9X+x+E0cygp4nfOniCvZcGfHJ9n2uDGZtyzOW6BY3cnZb8+c6Ar9zq82rdJ24U9HTJqihL2p9nU2a24QTaWHJiLf/58AovvDzi+YMRH96qKPslu9UK+/WAt6eBm9WQbx+dw/sDYtEjlCWikcJzGfQl1Xfud8pKX1z4hOQzX/5Vd/dTwvIeSoeZ0dQzvJllLcCNSCJixM6eNKtbqtq7umyIWec6nXuQWajPOVwdZGqbdCDHXx1C13fYNyAxuwu0bpCxwe5W9RfoVo5z2BY4hg6m0I1YrW3wnT9AiEWpNazjmBGL+akO2tahkfb6NoWOljNipB3N6jkXifV8gXEpcVRVcpeHy8CPc9qbE5k3dVHhQKnJF+CsEVo+4LWZtK8dENNFKsqzr/5F6w2+1SjY3b9Ms9c3GRU1ZRhwKA35gvPfoD9/bt857VbMOyxs7vP2kqfa+dWeaxX8s0Xvw3Fk0zqlpWyx0mTWCmcm5NIwHm6rNmo9rg5XGHs6++GA5acY2cuC+cBSyjJvtbcIsfn155k6UqddtZMW3zaKSec31p0JBQ09Yx1n/GlH/9bfPNb36Le2+Wf/tAP8vYbN1lfW8PkMnWbuHTxEhe3tkjVlOOizzMfe4q7R2PGVc0XP/scG4M+IQbu7u6REly+eJ7f+vp3iO78/E/9BG/d3ec/vdqQvEI+86//i8935uzF6Gx/O22e+n0Xpx91d/F+6829d07n13UX17KpRSlf+G0+Kie8nQpOLj/F3/7QJr/16gnn1oc0dcWsqhBJqMRMyQcrlEXB/smYlaIgpcRwZUBVNUynM2IQVldWaJs2b1Ys8HrKdPMaDNaQT335V33eMmK5/57h1mKH5gTF77PS+z1QzpeECFm+iHOfX+/MPd5OR2R8QDUa0+v18OEqs5MR/QuPYalBQreolrO0imLJSObEGLFkmCopJZR8j0kkZHNm5+VzS4hCIRA7g+8iCTlnr8Y5dK2yLvmpLS4wn26nnkWSZp2MJYsTJEuuTSCbnBbyu54tMRuX6Z/LKpKkxMbKOtbUXYf5ms8FysJIpSBbNgQJ3miF0J+qTvBW9COXuM5qsVAs8Pk/wFR2lBTmizHsAAAAABJRU5ErkJggg=="

local function notify(text, duration)
    pcall(function()
        game:GetService("StarterGui"):SetCore("SendNotification", {
            Title = "aThuan BloxFruit",
            Text = text,
            Duration = duration or 4,
        })
    end)
end

-- ============ AVATAR ASSET (dùng chung cho gate + overlay) ============
local avatarAssetId = nil
local function b64decode(data)
    local b64chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
    data = data:gsub("[^" .. b64chars .. "=", "")
    local result = {}
    local buffer = 0
    local bits = 0
    for i = 1, #data do
        local c = data:sub(i, i)
        if c == "=" then break end
        local pos = string.find(b64chars, c, 1, true) - 1
        buffer = buffer * 64 + pos
        bits = bits + 6
        if bits >= 8 then
            bits = bits - 8
            local byte = math.floor(buffer / (2 ^ bits))
            buffer = buffer % (2 ^ bits)
            table.insert(result, string.char(byte))
        end
    end
    return table.concat(result)
end

pcall(function()
    if writefile and getcustomasset then
        local pngBytes = b64decode(AVATAR_B64)
        writefile("aThuanAvatar.png", pngBytes)
        avatarAssetId = getcustomasset("aThuanAvatar.png")
    end
end)
if not avatarAssetId then
    avatarAssetId = "rbxassetid://18782762381"
end

-- ============ OVERLAY: ĐÈ "TEDDY HUB" -> "ATHUAN BLOXFRUIT" + AVATAR ============
-- Chạy nền vĩnh viễn, tự quét mọi UI trong executor, đè chữ + avatar của script gốc
local function applyOverlay(root)
    -- Đè chữ "Teddy Hub" thành "aThuan BloxFruit"
    pcall(function()
        for _, obj in ipairs(root:GetDescendants()) do
            if obj:IsA("TextLabel") or obj:IsA("TextButton") then
                local t = obj.Text or ""
                if t ~= "" and string.find(string.lower(t), "teddy") then
                    obj.Text = string.gsub(t, "[Tt][Ee][Dd][Dd][Yy]%s*[Hh][Uu][Bb]", "aThuan BloxFruit")
                    if string.find(string.lower(obj.Text), "teddy") then
                        obj.Text = string.gsub(obj.Text, "[Tt][Ee][Dd][Dd][Yy]", "aThuan")
                    end
                end
            end
        end
    end)
    -- Đè avatar/logo của script gốc bằng avatar aThuan
    pcall(function()
        for _, obj in ipairs(root:GetDescendants()) do
            if obj:IsA("ImageLabel") or obj:IsA("ImageButton") then
                local n = string.lower(obj.Name or "")
                if string.find(n, "teddy") or string.find(n, "logo") or string.find(n, "avatar") or string.find(n, "icon") then
                    obj.Image = avatarAssetId
                end
                -- Đè luôn mọi avatar roblox (rbxthumb) của script gốc
                pcall(function()
                    local img = tostring(obj.Image or "")
                    if string.find(img, "rbxthumb", 1, true) or string.find(img, "rbxassetid://18782762381", 1, true) then
                        obj.Image = avatarAssetId
                    end
                end)
            end
            -- Đè link Discord cũ của script gốc bằng link mới
            if obj:IsA("TextLabel") or obj:IsA("TextButton") then
                pcall(function()
                    local t = obj.Text or ""
                    if string.find(t, "discord.gg/", 1, true) then
                        obj.Text = string.gsub(t, "discord%.gg/[%w%-_]+", CONFIG.DiscordUrl)
                    end
                end)
            end
        end
    end)
end

local overlayTargets = {}
local function getOverlayRoots()
    local roots = {}
    if gethui then
        local ok, hu = pcall(gethui)
        if ok and hu then table.insert(roots, hu) end
    end
    pcall(function()
        local cg = game:GetService("CoreGui")
        if cg then table.insert(roots, cg) end
    end)
    table.insert(roots, PlayerGui)
    return roots
end

local function overlayTick()
    for _, root in ipairs(getOverlayRoots()) do
        applyOverlay(root)
    end
end

-- Poll overlay mỗi 2s + listener UI mới (UI load sau vẫn bị đè)
task.spawn(function()
    while true do
        overlayTick()
        task.wait(2)
    end
end)
task.spawn(function()
    for _, root in ipairs(getOverlayRoots()) do
        pcall(function()
            root.DescendantAdded:Connect(function(desc)
                task.wait(0.1)
                applyOverlay(desc)
            end)
        end)
    end
end)

-- ============ HỦY BẢNG KEY THỨ 2 CỦA SCRIPT GỐC ============
task.spawn(function()
    local patterns = { "KEY SYSTEM", "Key System", "LẤY LINK KEY", "KIỂM TRA KEY", "Teddy Hub", "TEDDY HUB" }
    local deadline = os.time() + 60
    while os.time() < deadline do
        for _, gui in ipairs(PlayerGui:GetChildren()) do
            if gui:IsA("ScreenGui") and gui.Name ~= "aThuanGate" then
                for _, obj in ipairs(gui:GetDescendants()) do
                    if obj:IsA("TextLabel") or obj:IsA("TextButton") then
                        local t = obj.Text or ""
                        for _, pat in ipairs(patterns) do
                            if string.find(t, pat, 1, true) then
                                local root = obj
                                for _ = 1, 6 do
                                    if root.Parent and root.Parent ~= PlayerGui then
                                        root = root.Parent
                                    end
                                end
                                pcall(function() root:Destroy() end)
                                notify("Đã tắt bảng key của script gốc", 3)
                                return
                            end
                        end
                    end
                end
            end
        end
        task.wait(0.5)
    end
end)

-- ============ GATE KEY UI (GALAXY THEME) ============
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "aThuanGate"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
pcall(function() ScreenGui.Parent = PlayerGui end)

-- ===== Nền tối kiểu vũ trụ + nebula nhiều màu =====
local BG = Instance.new("Frame")
BG.Size = UDim2.new(1, 0, 1, 0)
BG.BackgroundColor3 = Color3.fromRGB(5, 0, 15)
BG.BorderSizePixel = 0
BG.Parent = ScreenGui

local BgGradient = Instance.new("UIGradient")
BgGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(8, 0, 25)),
    ColorSequenceKeypoint.new(0.35, Color3.fromRGB(30, 5, 70)),
    ColorSequenceKeypoint.new(0.7, Color3.fromRGB(15, 0, 40)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(3, 0, 12)),
})
BgGradient.Rotation = 115
BgGradient.Parent = BG

-- Nebula tím/hồng/xanh mờ tạo chiều sâu galaxy
local function makeNebula(size, pos, color, transparency)
    local n = Instance.new("Frame")
    n.Size = UDim2.new(0, size, 0, size)
    n.Position = pos
    n.BackgroundColor3 = color
    n.BackgroundTransparency = transparency
    n.BorderSizePixel = 0
    n.Parent = BG
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(1, 0)
    c.Parent = n
    local g = Instance.new("UIGradient")
    g.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.2),
        NumberSequenceKeypoint.new(0.5, 0.6),
        NumberSequenceKeypoint.new(1, 1),
    })
    g.Parent = n
    return n
end

local nebula1 = makeNebula(500, UDim2.new(0.1, 0, 0.05, 0), Color3.fromRGB(120, 30, 200), 0.93)
local nebula2 = makeNebula(450, UDim2.new(0.65, 0, 0.55, 0), Color3.fromRGB(200, 50, 150), 0.95)
local nebula3 = makeNebula(380, UDim2.new(0.55, 0, 0.02, 0), Color3.fromRGB(40, 90, 220), 0.94)

-- ===== HIỆU ỨNG GALAXY: NGÔI SAO RƠI (particle) =====
local starFolder = Instance.new("Frame")
starFolder.Size = UDim2.new(1, 0, 1, 0)
starFolder.BackgroundTransparency = 1
starFolder.Parent = BG

local stars = {}
local STAR_COUNT = 110

math.randomseed(os.time())

local STAR_COLORS = {
    Color3.fromRGB(255, 255, 255),
    Color3.fromRGB(190, 160, 255),
    Color3.fromRGB(140, 190, 255),
    Color3.fromRGB(255, 210, 150),
    Color3.fromRGB(255, 160, 220),
}

for i = 1, STAR_COUNT do
    local star = Instance.new("Frame")
    local size = math.random(1, 3)
    star.Size = UDim2.new(0, size, 0, size)
    star.Position = UDim2.new(math.random(), 0, math.random(), 0)
    star.BackgroundColor3 = STAR_COLORS[math.random(1, #STAR_COLORS)]
    star.BackgroundTransparency = math.random(10, 70) / 100
    star.BorderSizePixel = 0
    star.Parent = starFolder

    local glow = Instance.new("UIStroke")
    glow.Color = star.BackgroundColor3
    glow.Thickness = 0.5
    glow.Transparency = 0.5
    glow.Parent = star

    table.insert(stars, {
        obj = star,
        speed = math.random(15, 75) / 100,
        drift = (math.random() - 0.5) * 0.0005,
        twinklePhase = math.random() * math.pi * 2,
        twinkleSpeed = math.random(2, 6),
    })
end

-- Vòng lặp animation: sao rơi nhẹ + trôi ngang + nhấp nháy
local elapsed = 0
local conn = RunService.RenderStepped:Connect(function(dt)
    elapsed = elapsed + dt
    for _, s in ipairs(stars) do
        local pos = s.obj.Position
        local newY = pos.Y.Scale + s.speed * dt
        local newX = pos.X.Scale + s.drift
        if newY > 1.02 then
            newY = -0.02
            newX = math.random()
        end
        if newX > 1.02 then newX = -0.02 end
        if newX < -0.02 then newX = 1.02 end
        s.obj.Position = UDim2.new(newX, 0, newY, 0)
        -- Twinkle: nhấp nháy nhẹ như sao thật
        local tw = 0.5 + 0.5 * math.sin(elapsed * s.twinkleSpeed + s.twinklePhase)
        s.obj.BackgroundTransparency = 0.15 + 0.55 * tw
    end
end)

-- Thiên hà xoay (3 dải sáng mờ xoay chậm)
local galaxy1 = Instance.new("Frame")
galaxy1.Size = UDim2.new(0, 600, 0, 600)
galaxy1.Position = UDim2.new(0.5, -300, 0.5, -300)
galaxy1.BackgroundColor3 = Color3.fromRGB(80, 20, 160)
galaxy1.BackgroundTransparency = 0.92
galaxy1.BorderSizePixel = 0
galaxy1.Parent = BG
local gc1 = Instance.new("UICorner")
gc1.CornerRadius = UDim.new(1, 0)
gc1.Parent = galaxy1

local galaxy2 = Instance.new("Frame")
galaxy2.Size = UDim2.new(0, 400, 0, 400)
galaxy2.Position = UDim2.new(0.5, -200, 0.5, -200)
galaxy2.BackgroundColor3 = Color3.fromRGB(40, 80, 200)
galaxy2.BackgroundTransparency = 0.94
galaxy2.BorderSizePixel = 0
galaxy2.Parent = BG
local gc2 = Instance.new("UICorner")
gc2.CornerRadius = UDim.new(1, 0)
gc2.Parent = galaxy2

local galaxy3 = Instance.new("Frame")
galaxy3.Size = UDim2.new(0, 300, 0, 300)
galaxy3.Position = UDim2.new(0.5, -150, 0.5, -150)
galaxy3.BackgroundColor3 = Color3.fromRGB(220, 60, 160)
galaxy3.BackgroundTransparency = 0.95
galaxy3.BorderSizePixel = 0
galaxy3.Parent = BG
local gc3 = Instance.new("UICorner")
gc3.CornerRadius = UDim.new(1, 0)
gc3.Parent = galaxy3

task.spawn(function()
    while galaxy1.Parent do
        TweenService:Create(galaxy1, TweenInfo.new(20, Enum.EasingStyle.Linear), {
            Rotation = 360
        }):Play()
        TweenService:Create(galaxy2, TweenInfo.new(30, Enum.EasingStyle.Linear, Enum.EasingDirection.Out), {
            Rotation = -360
        }):Play()
        TweenService:Create(galaxy3, TweenInfo.new(25, Enum.EasingStyle.Linear), {
            Rotation = 360
        }):Play()
        task.wait(20)
    end
end)

-- ===== FRAME CHÍNH =====
local Frame = Instance.new("Frame")
Frame.Size = UDim2.new(0, 400, 0, 340)
Frame.Position = UDim2.new(0.5, -200, 0.5, -170)
Frame.BackgroundColor3 = Color3.fromRGB(15, 10, 30)
Frame.BorderSizePixel = 0
Frame.Parent = ScreenGui

local UICorner = Instance.new("UICorner")
UICorner.CornerRadius = UDim.new(0, 16)
UICorner.Parent = Frame

local UIStroke = Instance.new("UIStroke")
UIStroke.Color = CONFIG.AccentColor
UIStroke.Thickness = 2
UIStroke.Parent = Frame

local UIGradient = Instance.new("UIGradient")
UIGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(40, 10, 80)),
    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(75, 0, 130)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(20, 0, 50)),
})
UIGradient.Transparency = NumberSequence.new({
    NumberSequenceKeypoint.new(0, 0.1),
    NumberSequenceKeypoint.new(1, 0.25),
})
UIGradient.Parent = Frame

-- Avatar aThuan: overlay + fallback avatar hình sao nếu không có ảnh
local AvatarFrame = Instance.new("Frame")
AvatarFrame.Size = UDim2.new(0, 74, 0, 74)
AvatarFrame.Position = UDim2.new(0.5, -37, 0, 12)
AvatarFrame.BackgroundTransparency = 1
AvatarFrame.Parent = Frame

local Avatar = Instance.new("ImageLabel")
Avatar.Size = UDim2.new(1, 0, 1, 0)
Avatar.BackgroundTransparency = 1
Avatar.Image = avatarAssetId
Avatar.Parent = AvatarFrame

-- Phát hiện avatar load lỗi -> fallback sang avatar sao tự vẽ
local avatarFailed = false
Avatar.MouseEnter:Connect(function() end) -- noop giữ property
task.spawn(function()
    task.wait(3)
    if not avatarFailed and Avatar.IsLoaded == false then
        avatarFailed = true
        Avatar.Image = "rbxassetid://18782762381"
    end
end)

-- Fallback đẹp: avatar sao galaxy tự vẽ bằng Frame (luôn hiện, không cần asset)
local AvatarStar = Instance.new("Frame")
AvatarStar.Size = UDim2.new(0, 58, 0, 58)
AvatarStar.Position = UDim2.new(0.5, -29, 0.5, -29)
AvatarStar.BackgroundColor3 = Color3.fromRGB(90, 40, 180)
AvatarStar.BackgroundTransparency = 0.1
AvatarStar.BorderSizePixel = 0
AvatarStar.Visible = false
AvatarStar.Parent = AvatarFrame
local AvatarStarCorner = Instance.new("UICorner")
AvatarStarCorner.CornerRadius = UDim.new(1, 0)
AvatarStarCorner.Parent = AvatarStar
local AvatarStarStroke = Instance.new("UIStroke")
AvatarStarStroke.Color = Color3.fromRGB(255, 215, 0)
AvatarStarStroke.Thickness = 2
AvatarStarStroke.Parent = AvatarStar
local AvatarStarText = Instance.new("TextLabel")
AvatarStarText.Size = UDim2.new(1, 0, 1, 0)
AvatarStarText.BackgroundTransparency = 1
AvatarStarText.Text = "★"
AvatarStarText.TextColor3 = Color3.fromRGB(255, 235, 150)
AvatarStarText.Font = Enum.Font.GothamBold
AvatarStarText.TextSize = 32
AvatarStarText.Parent = AvatarStar

task.spawn(function()
    task.wait(4)
    if not Avatar.IsLoaded then
        AvatarStar.Visible = true
    end
end)

local AvatarCorner = Instance.new("UICorner")
AvatarCorner.CornerRadius = UDim.new(1, 0)
AvatarCorner.Parent = Avatar

local AvatarStroke = Instance.new("UIStroke")
AvatarStroke.Color = Color3.fromRGB(180, 120, 255)
AvatarStroke.Thickness = 2
AvatarStroke.Parent = Avatar

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 44)
Title.Position = UDim2.new(0, 0, 0, 84)
Title.BackgroundTransparency = 1
Title.Text = CONFIG.GateTitle
Title.TextColor3 = Color3.fromRGB(230, 220, 255)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 26
Title.Parent = Frame

local TitleGradient = Instance.new("UIGradient")
TitleGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(200, 150, 255)),
    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 255, 255)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(150, 100, 255)),
})
TitleGradient.Parent = Title

local Subtitle = Instance.new("TextLabel")
Subtitle.Size = UDim2.new(1, 0, 0, 22)
Subtitle.Position = UDim2.new(0, 0, 0, 128)
Subtitle.BackgroundTransparency = 1
Subtitle.Text = "✦ Nhập key để tiếp tục ✦"
Subtitle.TextColor3 = Color3.fromRGB(180, 160, 220)
Subtitle.Font = Enum.Font.Gotham
Subtitle.TextSize = 14
Subtitle.Parent = Frame

local KeyBox = Instance.new("TextBox")
KeyBox.Size = UDim2.new(1, -60, 0, 42)
KeyBox.Position = UDim2.new(0, 30, 0, 160)
KeyBox.BackgroundColor3 = Color3.fromRGB(25, 15, 45)
KeyBox.Text = ""
KeyBox.PlaceholderText = "Nhập key của bạn..."
KeyBox.TextColor3 = Color3.fromRGB(255, 255, 255)
KeyBox.PlaceholderColor3 = Color3.fromRGB(120, 100, 160)
KeyBox.Font = Enum.Font.Gotham
KeyBox.TextSize = 15
KeyBox.Parent = Frame

local UICorner2 = Instance.new("UICorner")
UICorner2.CornerRadius = UDim.new(0, 10)
UICorner2.Parent = KeyBox

local UIStroke2 = Instance.new("UIStroke")
UIStroke2.Color = Color3.fromRGB(100, 60, 180)
UIStroke2.Thickness = 1.5
UIStroke2.Parent = KeyBox

local CheckBtn = Instance.new("TextButton")
CheckBtn.Size = UDim2.new(1, -60, 0, 42)
CheckBtn.Position = UDim2.new(0, 30, 0, 212)
CheckBtn.BackgroundColor3 = CONFIG.AccentColor
CheckBtn.Text = "KIỂM TRA KEY"
CheckBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CheckBtn.Font = Enum.Font.GothamBold
CheckBtn.TextSize = 16
CheckBtn.Parent = Frame

local CheckGradient = Instance.new("UIGradient")
CheckGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(160, 60, 255)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(90, 20, 200)),
})
CheckGradient.Parent = CheckBtn

local UICorner3 = Instance.new("UICorner")
UICorner3.CornerRadius = UDim.new(0, 10)
UICorner3.Parent = CheckBtn

local Status = Instance.new("TextLabel")
Status.Size = UDim2.new(1, -40, 0, 22)
Status.Position = UDim2.new(0, 20, 0, 264)
Status.BackgroundTransparency = 1
Status.Text = ""
Status.TextColor3 = Color3.fromRGB(255, 120, 120)
Status.Font = Enum.Font.Gotham
Status.TextSize = 13
Status.Parent = Frame

-- ===== HÀNG NÚT DƯỚI: LẤY KEY | DISCORD =====
local BottomRow = Instance.new("Frame")
BottomRow.Size = UDim2.new(1, -60, 0, 34)
BottomRow.Position = UDim2.new(0, 30, 0, 290)
BottomRow.BackgroundTransparency = 1
BottomRow.Parent = Frame

local function makeMiniBtn(text, accent)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0.485, 0, 1, 0)
    btn.BackgroundColor3 = Color3.fromRGB(30, 18, 55)
    btn.Text = text
    btn.TextColor3 = accent
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 13
    btn.Parent = BottomRow
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 8)
    c.Parent = btn
    local s = Instance.new("UIStroke")
    s.Color = accent
    s.Thickness = 1
    s.Transparency = 0.4
    s.Parent = btn
    btn.MouseEnter:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.12), {BackgroundColor3 = Color3.fromRGB(45, 28, 80)}):Play()
    end)
    btn.MouseLeave:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.12), {BackgroundColor3 = Color3.fromRGB(30, 18, 55)}):Play()
    end)
    return btn
end

local GetKeyBtn = makeMiniBtn("🔑 LẤY KEY", Color3.fromRGB(255, 215, 0))
local DiscordBtn = makeMiniBtn("💬 DISCORD", Color3.fromRGB(120, 170, 255))
DiscordBtn.Position = UDim2.new(0.515, 0, 0, 0)

local function copyText(txt)
    local ok = pcall(function()
        if setclipboard then setclipboard(txt) end
        if toclipboard then toclipboard(txt) end
    end)
    return ok
end

GetKeyBtn.MouseButton1Click:Connect(function()
    if copyText(CONFIG.GetKeyUrl) then
        GetKeyBtn.Text = "✓ ĐÃ COPY LINK KEY"
        notify("Đã copy link lấy key! Dán vào trình duyệt để lấy key", 4)
        task.wait(2)
        GetKeyBtn.Text = "🔑 LẤY KEY"
    else
        notify("Link lấy key: " .. CONFIG.GetKeyUrl, 8)
    end
end)

DiscordBtn.MouseButton1Click:Connect(function()
    if copyText(CONFIG.DiscordUrl) then
        DiscordBtn.Text = "✓ ĐÃ COPY DISCORD"
        notify("Đã copy link Discord mới!", 4)
        task.wait(2)
        DiscordBtn.Text = "💬 DISCORD"
    else
        notify("Discord: " .. CONFIG.DiscordUrl, 8)
    end
end)

-- Hiệu ứng hover cho nút
CheckBtn.MouseEnter:Connect(function()
    TweenService:Create(CheckBtn, TweenInfo.new(0.15), {Size = UDim2.new(1, -55, 0, 45)}):Play()
end)
CheckBtn.MouseLeave:Connect(function()
    TweenService:Create(CheckBtn, TweenInfo.new(0.15), {Size = UDim2.new(1, -60, 0, 42)}):Play()
end)

-- Hiệu ứng rung frame khi key sai
local function shakeFrame()
    local origPos = Frame.Position
    for i = 1, 6 do
        Frame.Position = origPos + UDim2.new(0, (i % 2 == 0) and 8 or -8, 0, 0)
        task.wait(0.04)
    end
    Frame.Position = origPos
end

local checking = false
CheckBtn.MouseButton1Click:Connect(function()
    if checking then return end
    local key = KeyBox.Text or ""
    -- Trim khoảng trắng / xuống dòng / tab ở 2 đầu + bỏ dấu ngoặc kép
    key = (key:gsub("^[%s\"']+")):gsub("[%s\"']+$", "")
    if key == "" then
        Status.Text = "Vui lòng nhập key!"
        Status.TextColor3 = Color3.fromRGB(255, 120, 120)
        shakeFrame()
        return
    end
    checking = true
    CheckBtn.Text = "Đang kiểm tra..."
    Status.Text = ""

    local ok, result = pcall(function()
        return game:HttpGet(CONFIG.KeysUrl)
    end)

    if not ok then
        Status.Text = "⚠ Lỗi kết nối server, thử lại!"
        Status.TextColor3 = Color3.fromRGB(255, 200, 80)
        checking = false
        CheckBtn.Text = "KIỂM TRA KEY"
        return
    end

    local success, keys = pcall(function()
        return HttpService:JSONDecode(result)
    end)

    -- Hỗ trợ 2 shape: {"keys":[...]} hoặc ["..."] hoặc {"KEY":true}
    local keyList = {}
    local hasList = false
    if success and keys then
        if type(keys) == "table" then
            if type(keys.keys) == "table" then
                hasList = true
                for _, k in ipairs(keys.keys) do
                    if type(k) == "string" then table.insert(keyList, k) end
                end
            elseif type(keys.valid_keys) == "table" then
                hasList = true
                for _, k in ipairs(keys.valid_keys) do
                    if type(k) == "string" then table.insert(keyList, k) end
                end
            elseif #keys > 0 and type(keys[1]) == "string" then
                hasList = true
                for _, k in ipairs(keys) do table.insert(keyList, k) end
            else
                -- shape {"KEY": true/false}
                for k, v in pairs(keys) do
                    if type(k) == "string" and v then table.insert(keyList, k) end
                end
                hasList = #keyList > 0
            end
        end
    end

    -- So khớp: trim từng key trong list + so case-insensitive để tránh lệch hoa/thường
    local valid = false
    if hasList then
        local lowerKey = string.lower(key)
        for _, k in ipairs(keyList) do
            local kk = (k:gsub("^[%s\"']+")):gsub("[%s\"']+$", "")
            if kk == key or string.lower(kk) == lowerKey then
                valid = true
                break
            end
        end
    end

    if not hasList then
        warn("[aThuan] keys.json fetch/parse fail: ok=" .. tostring(ok) .. " success=" .. tostring(success) .. " body=" .. tostring(result):sub(1, 200))
        Status.Text = "⚠ Không kiểm tra được key (server lỗi), thử lại!"
        Status.TextColor3 = Color3.fromRGB(255, 200, 80)
        checking = false
        CheckBtn.Text = "KIỂM TRA KEY"
        return
    end

    if valid then
        Status.Text = "Key hợp lệ! Đang vào script..."
        Status.TextColor3 = Color3.fromRGB(120, 255, 120)
        CheckBtn.Text = "THÀNH CÔNG ✓"
        notify("Key hợp lệ! Chúc bạn chơi game vui vẻ", 5)
        task.wait(1)
        if conn then conn:Disconnect() end
        ScreenGui:Destroy()

        -- Load script gốc (nokey) sau khi qua gate
        task.spawn(function()
            local okLoad, err = pcall(function()
                local src = game:HttpGet(CONFIG.Source)
                local f, lerr = loadstring(src)
                if not f then error("loadstring fail: " .. tostring(lerr)) end
                f()
            end)
            if not okLoad then
                warn("[aThuan] Lỗi load script gốc: " .. tostring(err))
            end
        end)
    else
        Status.Text = "Key sai hoặc hết hạn!"
        Status.TextColor3 = Color3.fromRGB(255, 120, 120)
        CheckBtn.Text = "KIỂM TRA KEY"
        checking = false
        shakeFrame()
    end
end)

notify("aThuan BloxFruit đã sẵn sàng! Nhập key để vào script", 5)
