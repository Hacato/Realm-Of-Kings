local s,id=GetID()
Duel.LoadScript("penguin_custom.lua")
local P=PenguinCustom
s.listed_names={69792699};s.listed_series={P.SET}
function s.initial_effect(c)
 Synchro.AddProcedure(c,aux.FilterBoolFunctionEx(Card.IsAttribute,ATTRIBUTE_WATER),1,1,Synchro.NonTuner(nil),1,99);c:EnableReviveLimit()
 local f=function(tc) return tc:IsCode(69792699) and not tc:IsForbidden() end
 P.effect(c,EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O,EVENT_SPSUMMON_SUCCESS,nil,0,nil,function(e,tp,eg,ep,ev,re,r,rp,chk)
  if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0 and Duel.IsExistingMatchingCard(aux.NecroValleyFilter(f),tp,LOCATION_DECK|LOCATION_GRAVE,0,1,nil) end
 end,function(e,tp)
  if not c:IsRelateToEffect(e) or c:IsFacedown() or Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 then return end
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP);local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(f),tp,LOCATION_DECK|LOCATION_GRAVE,0,1,1,nil);if #g>0 then Duel.Equip(tp,g:GetFirst(),c) end
 end,function(e) return c:IsSynchroSummoned() end,nil,CATEGORY_EQUIP,EFFECT_FLAG_DELAY)
 local e=Effect.CreateEffect(c);e:SetType(EFFECT_TYPE_FIELD);e:SetCode(EFFECT_INDESTRUCTABLE_EFFECT);e:SetRange(LOCATION_MZONE);e:SetTargetRange(LOCATION_SZONE,0);e:SetTarget(aux.TargetBoolFunction(Card.IsFaceup));e:SetValue(1);c:RegisterEffect(e)
 local a,b=P.target(P.flipfilter,LOCATION_MZONE,LOCATION_MZONE,1,1,CATEGORY_POSITION,P.flip,HINTMSG_POSCHANGE)
 local ef=P.effect(c,EFFECT_TYPE_IGNITION,nil,LOCATION_MZONE,1,nil,a,b,nil,nil,CATEGORY_POSITION,EFFECT_FLAG_CARD_TARGET);ef:SetCountLimit(2)
end
