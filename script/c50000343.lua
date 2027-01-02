--Gasmoxian Shipment
local s,id=GetID()
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetCategory(CATEGORY_TOHAND|CATEGORY_SEARCH|CATEGORY_DRAW)
 e:SetType(EFFECT_TYPE_ACTIVATE)
 e:SetCode(EVENT_FREE_CHAIN)
 e:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
 e:SetCost(s.cost)
 e:SetTarget(s.tg)
 e:SetOperation(s.op)
 c:RegisterEffect(e)
end
function s.search(c,lv)
 return c:IsSetCard(0x710) and c:IsMonster() and c:HasLevel() and c:GetLevel()~=lv and c:IsAbleToHand()
end
function s.costfilter(c,tp)
 return c:IsSetCard(0x1710) and c:IsMonster() and (not c:IsOnField() or c:IsFaceup()) and c:IsAbleToGraveAsCost()
  and (Duel.IsPlayerCanDraw(tp,2) or (c:HasLevel() and Duel.IsExistingMatchingCard(s.search,tp,LOCATION_DECK,0,1,nil,c:GetLevel())))
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.costfilter,tp,LOCATION_HAND|LOCATION_MZONE,0,1,nil,tp) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
 local tc=Duel.SelectMatchingCard(tp,s.costfilter,tp,LOCATION_HAND|LOCATION_MZONE,0,1,1,nil,tp):GetFirst()
 e:SetLabel(tc:HasLevel() and tc:GetLevel() or -1)
 Duel.SendtoGrave(tc,REASON_COST)
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return true end
 local lv=e:GetLabel()
 local b1=lv>=0 and Duel.IsExistingMatchingCard(s.search,tp,LOCATION_DECK,0,1,nil,lv)
 local b2=Duel.IsPlayerCanDraw(tp,2)
 local op=Duel.SelectEffect(tp,{b1,aux.Stringid(id,0)},{b2,aux.Stringid(id,1)})
 e:SetLabel(lv,op)
 if op==1 then
  e:SetCategory(CATEGORY_TOHAND|CATEGORY_SEARCH)
  Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
 else
  e:SetCategory(CATEGORY_DRAW)
  Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,2)
 end
end
function s.op(e,tp,eg,ep,ev,re,r,rp)
 local lv,op=e:GetLabel()
 if op==1 then
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
  local g=Duel.SelectMatchingCard(tp,s.search,tp,LOCATION_DECK,0,1,1,nil,lv)
  if #g>0 then Duel.SendtoHand(g,nil,REASON_EFFECT) Duel.ConfirmCards(1-tp,g) end
 else Duel.Draw(tp,2,REASON_EFFECT) end
end
