--Psybernated Adventurer Alexa
Duel.LoadScript("psyber-utility.lua")
local s,id=GetID()
local p=Psyber
function s.initial_effect(c)
 Pendulum.AddProcedure(c)
 local e=p.effect(c,nil,EFFECT_TYPE_FIELD,EFFECT_EXTRA_SUMMON_COUNT,LOCATION_PZONE,nil,nil,nil,function(e) return p.other(e:GetHandler(),false) end)
 e:SetTargetRange(LOCATION_HAND|LOCATION_MZONE,0);e:SetTarget(aux.TargetBoolFunction(p.mon))
 p.effect(c,0,EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O,EVENT_REMOVE,nil,nil,CATEGORY_TOHAND,EFFECT_FLAG_CARD_TARGET|EFFECT_FLAG_DELAY,nil,nil,p.recovertg(id),p.recoverop)
end
