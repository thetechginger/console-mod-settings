#!/bin/bash
# Test data only: 30 pretend mods with names out of order, one long name, and one with many options.
# Usage: ./fake_mods.sh   |  --remove
D="${GAME_DIR:-$HOME/.local/share/Steam/steamapps/common/Cyberpunk 2077}/r6/cache/tweaks"
rm -f "$D"/cmm_fake_*.json
[ "$1" = --remove ] && { echo "Fake mods removed."; exit; }
mkdir -p "$D"
python3 -I - "$D" <<'P'
import json,sys
names="Zetatech Tuner,Arasaka Alarms,Night Market,Braindance Filters,Kabuki Lights,Vehicle Paint,Quiet Radio,Photo Extras,Ripper Prices,Drone Friends,Loot Cleaner,Stash Sorter,Crowd Control,Weather Pick,Holo Calls,Elevator Speed,Food Buffs,Junk Seller,Map Declutter,Nomad Trails,Optics Zoom,Gig Tracker,Sleep Bonus,Metro Rides,Ammo Counter,Tattoo Shop,Ultra Long Mod Name To See Whether The Row Cuts It Off,Wardrobe Slots,Aardvark Options,Yorinobu Mode".split(',')
for n,name in enumerate(names,1):
    i="Fake%02d"%n
    count=10 if name=="Aardvark Options" else 2
    opts=["cmm_fake_%02d_%d|Option %d|Off|Low|High|?Description for option %d"%(n,k,k,k) for k in range(1,count+1)]
    json.dump({"Debug.CW_ImmuneSystem.items":{"!append":[i]},"ConsoleModSettings.%s.name"%i:name,"ConsoleModSettings.%s.options"%i:opts},open("%s/cmm_fake_%02d.json"%(sys.argv[1],n),"w"))
print("Added",len(names),"fake mods.")
P
