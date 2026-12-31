local s,id=GetID()
Duel.LoadScript("requipped.lua")
local R=Requipped
s.listed_series={R.SET}
function s.initial_effect(c)
 c:EnableReviveLimit();Xyz.AddProcedure(c,aux.FilterBoolFunctionEx(Card.IsRace,RACE_WARRIOR),4,2)
 R.commander(c,SUMMON_TYPE_XYZ)
 local tg,op=R.search(R.card,LOCATION_DECK)
 R.effect(c,EFFECT_TYPE_IGNITION,nil,LOCATION_MZONE,1,id,tg,op,nil,Cost.DetachFromSelf(1),CATEGORY_TOHAND|CATEGORY_SEARCH)
 local tg2,op2=R.summon(LOCATION_GRAVE,id)
 R.effect(c,EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O,EVENT_TO_GRAVE,nil,2,{id,1},tg2,op2,function(e) return c:IsPreviousLocation(LOCATION_ONFIELD) end,nil,CATEGORY_SPECIAL_SUMMON,EFFECT_FLAG_DELAY)
end
