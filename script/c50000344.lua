--Gasmoxian Racing
local s,id=GetID()
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetCategory(CATEGORY_TOGRAVE|CATEGORY_COUNTER)
 e:SetType(EFFECT_TYPE_ACTIVATE)
 e:SetCode(EVENT_FREE_CHAIN)
 e:SetTarget(s.tg)
 e:SetOperation(s.op)
 c:RegisterEffect(e)
end
s.counter_place_list={0x1148}
function s.filter(c)
 return c:IsSetCard(0x710) and c:IsMonster() and c:IsAbleToGrave()
end
function s.counterfilter(c)
 return c:IsFaceup() and c:IsCanAddCounter(0x1148,1)
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.filter,tp,LOCATION_DECK,0,1,nil) end
 Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,1,tp,LOCATION_DECK)
end
function s.op(e,tp,eg,ep,ev,re,r,rp)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
 local tc=Duel.SelectMatchingCard(tp,s.filter,tp,LOCATION_DECK,0,1,1,nil):GetFirst()
 if tc and Duel.SendtoGrave(tc,REASON_EFFECT)>0 and tc:IsRace(RACE_REPTILE) and tc:IsLocation(LOCATION_GRAVE)
  and Duel.IsExistingMatchingCard(s.counterfilter,tp,0,LOCATION_ONFIELD,1,nil) and Duel.SelectYesNo(tp,aux.Stringid(id,0)) then
  Duel.BreakEffect()
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)
  local sc=Duel.SelectMatchingCard(tp,s.counterfilter,tp,0,LOCATION_ONFIELD,1,1,nil):GetFirst()
  if sc then sc:AddCounter(0x1148,1) end
 end
end
