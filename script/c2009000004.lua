local s,id=GetID()
Duel.LoadScript("penguin_custom.lua")
local P=PenguinCustom
s.listed_series={P.SET};s.listed_names={80893872}
function s.initial_effect(c)
 Link.AddProcedure(c,function(tc) return tc:IsAttribute(ATTRIBUTE_WATER) and tc:IsLevelBelow(4) end,1,1);c:EnableReviveLimit()
 local e=Effect.CreateEffect(c);e:SetType(EFFECT_TYPE_FIELD);e:SetCode(EFFECT_EXTRA_SUMMON_COUNT);e:SetRange(LOCATION_MZONE);e:SetTargetRange(LOCATION_HAND|LOCATION_MZONE,0);e:SetTarget(function(_,tc) return tc:IsRace(RACE_AQUA) or (tc:IsAttribute(ATTRIBUTE_WATER) and tc:IsType(TYPE_TUNER)) end);c:RegisterEffect(e)
 local tg,op=P.search(function(tc) return tc:IsCode(80893872) and tc:IsAbleToHand() end,LOCATION_DECK)
 P.effect(c,EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O,EVENT_SPSUMMON_SUCCESS,nil,0,id,tg,op,function(e) return e:GetHandler():IsLinkSummoned() end,nil,CATEGORY_TOHAND,EFFECT_FLAG_DELAY)
 local a,b=P.revive(LOCATION_GRAVE|LOCATION_REMOVED,POS_FACEDOWN_DEFENSE,1)
 P.effect(c,EFFECT_TYPE_FIELD|EFFECT_TYPE_TRIGGER_O,EVENT_PHASE|PHASE_END,LOCATION_GRAVE,1,{id,1},a,b,nil,nil,CATEGORY_SPECIAL_SUMMON)
end
