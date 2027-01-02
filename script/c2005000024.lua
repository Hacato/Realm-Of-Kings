local s,id=GetID()
Duel.LoadScript("custompack_final.lua")
local F=CustomPackFinal
local SET=0x53
s.listed_series={SET}
function s.initial_effect(c)
 c:SetUniqueOnField(1,0,id)
 F.effect(c,EFFECT_TYPE_ACTIVATE,EVENT_FREE_CHAIN)
 local e=Effect.CreateEffect(c);e:SetType(EFFECT_TYPE_FIELD);e:SetCode(EFFECT_CANNOT_BE_EFFECT_TARGET);e:SetRange(LOCATION_SZONE);e:SetTargetRange(LOCATION_MZONE,0);e:SetTarget(aux.TargetBoolFunction(Card.IsSetCard,SET));e:SetValue(aux.tgoval);c:RegisterEffect(e)
 local f=function(tc,tp) return tc:IsSetCard(SET) and tc:IsMonster() and tc:IsAbleToHand() and not Duel.IsExistingMatchingCard(Card.IsCode,tp,LOCATION_ONFIELD|LOCATION_GRAVE,0,1,nil,tc:GetCode()) end
 local tg,op=F.search(f)
 F.effect(c,EFFECT_TYPE_IGNITION,nil,LOCATION_SZONE,0,true,tg,op,nil,nil,CATEGORY_TOHAND)
 local lf=function(tc) return tc:IsFaceup() and tc:IsAttribute(ATTRIBUTE_LIGHT) and tc:HasLevel() end
 F.effect(c,EFFECT_TYPE_IGNITION,nil,LOCATION_SZONE,1,nil,function(e,tp,eg,ep,ev,re,r,rp,chk)
  if chk==0 then return Duel.IsExistingMatchingCard(lf,tp,LOCATION_MZONE,0,1,nil) end
 end,function(e,tp)
  local lv=e:GetLabel();for tc in Duel.GetMatchingGroup(lf,tp,LOCATION_MZONE,0,nil):Iter() do local ef=Effect.CreateEffect(c);ef:SetType(EFFECT_TYPE_SINGLE);ef:SetCode(EFFECT_CHANGE_LEVEL);ef:SetValue(lv);ef:SetReset(F.RESET);tc:RegisterEffect(ef) end
 end,nil,function(e,tp,eg,ep,ev,re,r,rp,chk)
  if chk==0 then return c:IsAbleToGraveAsCost() end
  Duel.SendtoGrave(c,REASON_COST);e:SetLabel(Duel.AnnounceNumber(tp,3,4,5,6))
 end,CATEGORY_LVCHANGE)
end
