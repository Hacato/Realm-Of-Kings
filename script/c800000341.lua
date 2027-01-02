Duel.LoadScript("roks-albaz-travelers.lua")
local s,id=GetID()
s.listed_series={0x1cf,0x146}
s.listed_names={68468459}
function s.initial_effect(c) ROKTravelers.init(c,800000341) end
