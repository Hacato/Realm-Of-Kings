local s,id=GetID()
Duel.LoadScript("nemleria_custom.lua")
local N=NemleriaCustom
s.listed_series={N.SET}
s.listed_names={N.DREAM}
function s.initial_effect(c)
 N.effect(c,EFFECT_TYPE_ACTIVATE,EVENT_FREE_CHAIN)
 local e=Effect.CreateEffect(c);e:SetType(EFFECT_TYPE_FIELD);e:SetCode(EFFECT_IMMUNE_EFFECT);e:SetRange(LOCATION_SZONE);e:SetTargetRange(LOCATION_EXTRA,0);e:SetTarget(function(e,tc) return tc:IsFaceup() and tc:IsCode(N.DREAM) end);e:SetValue(function(e,te) return te:GetOwnerPlayer()~=e:GetHandlerPlayer() end);c:RegisterEffect(e)
 local tg,op=N.search(N.mon,LOCATION_DECK)
 N.effect(c,EFFECT_TYPE_IGNITION,nil,LOCATION_SZONE,0,true,tg,op,nil,N.banishcost(2),CATEGORY_TOHAND)
 N.effect(c,EFFECT_TYPE_FIELD|EFFECT_TYPE_TRIGGER_O,EVENT_REMOVE,LOCATION_SZONE,1,id,function(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.IsExistingMatchingCard(Card.IsAbleToRemove,tp,0,LOCATION_ONFIELD,1,nil) end end,function(e,tp) if c:IsRelateToEffect(e) then N.pop(e,tp,"ban") end end,function(e,tp,eg) return eg:IsExists(function(tc) return tc:IsPreviousLocation(LOCATION_EXTRA) and tc:IsPreviousControler(tp) and tc:IsFacedown() end,1,nil) end,nil,CATEGORY_REMOVE,EFFECT_FLAG_DELAY)
end
