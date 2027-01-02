local s,id=GetID()
Duel.LoadScript("witchcrafter_legacy.lua")
local W=WitchLegacy
s.listed_series={W.SET,W.RUM,W.RDM}
function s.initial_effect(c)
 W.xyzbase(c,3,2);W.place(c);W.pendsearch(c,id,W.card,LOCATION_DECK)
 local tg,op=W.summon(LOCATION_GRAVE);W.effect(c,EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O,EVENT_SPSUMMON_SUCCESS,nil,nil,nil,tg,op,nil,nil,CATEGORY_SPECIAL_SUMMON,EFFECT_FLAG_DELAY)
 W.pop(c,"destroy",true,LOCATION_MZONE,false,nil,nil,Cost.DetachFromSelf(1),true,LOCATION_MZONE,function(e,tp,tc,atk) if atk>0 then Duel.Damage(1-tp,atk,REASON_EFFECT) end end)
 W.mat(c,function(rc) W.battlelock(rc):SetReset(W.RESET) end)
end
