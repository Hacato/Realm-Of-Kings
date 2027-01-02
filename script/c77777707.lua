local s,id=GetID()
Duel.LoadScript("witchcrafter_legacy.lua")
local W=WitchLegacy
s.listed_series={W.SET,W.RUM,W.RDM}
function s.initial_effect(c)
 W.pendulum(c)
 W.pendboost(c)
 local e=Effect.CreateEffect(c);e:SetType(EFFECT_TYPE_FIELD);e:SetCode(EFFECT_SPSUMMON_PROC);e:SetRange(LOCATION_HAND);e:SetCountLimit(1,id);e:SetCondition(function(e,tc)
 if not tc then return true end;local tp=tc:GetControler();return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and W.pzones(tp):FilterCount(W.card,nil)==2 end);c:RegisterEffect(e)
 local tg,op=W.summon(LOCATION_GRAVE)
 W.effect(c,EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O,EVENT_SPSUMMON_SUCCESS,nil,nil,{id,1},tg,op,nil,nil,CATEGORY_SPECIAL_SUMMON,EFFECT_FLAG_DELAY)
end
