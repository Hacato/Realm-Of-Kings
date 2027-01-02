Duel.LoadScript("roks-albaz-travelers.lua")
local s,id=GetID()
s.listed_series={0x146,0x1cf}
s.listed_names={68468459}
function s.initial_effect(c) ROKTravelers.init(c,800000343) end
