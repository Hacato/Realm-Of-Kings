--Mystic Fauna Owl
Duel.LoadScript("mystic-fauna-utility.lua")
local s,id=GetID();local m=MysticFauna
function s.initial_effect(c)
 local f=function(c) return m.mon(c) and not c:IsCode(id) end
 m.decktrigger(c,id,1,CATEGORY_TOHAND|CATEGORY_SEARCH,m.thtg(LOCATION_DECK|LOCATION_GRAVE,f),m.thop(LOCATION_DECK|LOCATION_GRAVE,f))
 m.handproc(c,nil,LOCATION_HAND,function(e,tp) return Duel.IsExistingMatchingCard(function(c) return c:IsFaceup() and c:IsRace(RACE_BEAST) and ((c:HasLevel() and c:IsLevelBelow(2)) or (c:IsType(TYPE_XYZ) and c:IsRankBelow(2))) end,tp,LOCATION_MZONE,0,1,nil) end)
end
s.listed_series={0x40a}
