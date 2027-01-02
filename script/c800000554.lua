--Time Demolition Dragon Blastchronos
--Rush-to-TCG implementation: Maren Vale
local s,id=GetID()
local SET=0x801
local TIME=80987696
function s.initial_effect(c)
 c:EnableReviveLimit()
 Fusion.AddProcMix(c,true,true,800000533,function(c,fc,sumtype,tp)
  return c:IsRace(RACE_WYRM,fc,sumtype,tp) and c:HasLevel() and c:IsLevelAbove(7)
 end)
 local e=Effect.CreateEffect(c)
 e:SetDescription(aux.Stringid(id,0))
 e:SetType(EFFECT_TYPE_IGNITION)
 e:SetRange(LOCATION_MZONE)
 e:SetCategory(CATEGORY_ATKCHANGE+CATEGORY_TODECK+CATEGORY_TOHAND)
 e:SetCountLimit(1,id)
 e:SetCost(s.cost)
 e:SetTarget(s.tg)
 e:SetOperation(s.op)
 c:RegisterEffect(e)
end
s.listed_names={800000533,TIME}
s.listed_series={SET}
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsPlayerCanDiscardDeckAsCost(tp,3) end
 Duel.DiscardDeck(tp,3,REASON_COST)
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(Card.IsFaceup,tp,0,LOCATION_MZONE,1,nil) end
 Duel.SetPossibleOperationInfo(0,CATEGORY_TODECK,nil,3,tp,LOCATION_GRAVE)
 Duel.SetPossibleOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_GRAVE)
end
function s.stackfilter(c)
 return c:IsMonster() and not c:IsType(TYPE_EXTRA) and c:IsAbleToDeck()
end
function s.timefilter(c)
 return c:IsCode(TIME) and c:IsAbleToHand()
end
function s.op(e,tp)
 local c=e:GetHandler()
 local g=Duel.GetMatchingGroup(Card.IsFaceup,tp,0,LOCATION_MZONE,nil)
 if #g==0 then return end
 for tc in aux.Next(g) do
  local e1=Effect.CreateEffect(c)
  e1:SetType(EFFECT_TYPE_SINGLE)
  e1:SetCode(EFFECT_UPDATE_ATTACK)
  e1:SetValue(-1200)
  e1:SetReset(RESETS_STANDARD_PHASE_END)
  tc:RegisterEffect(e1)
 end
 local sg=Duel.GetMatchingGroup(aux.NecroValleyFilter(s.stackfilter),tp,LOCATION_GRAVE,0,nil)
 if #sg<3 or not Duel.SelectYesNo(tp,aux.Stringid(id,1)) then return end
 Duel.BreakEffect()
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
 local dg=sg:Select(tp,3,3,nil)
 Duel.SendtoDeck(dg,nil,SEQ_DECKTOP,REASON_EFFECT)
 local ct=dg:FilterCount(Card.IsLocation,nil,LOCATION_DECK)
 if ct>1 then Duel.SortDecktop(tp,tp,ct) end
 if ct==3 and Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.timefilter),tp,LOCATION_GRAVE,0,1,nil)
  and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then
  Duel.BreakEffect()
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
  local tg=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.timefilter),tp,LOCATION_GRAVE,0,1,1,nil)
  if #tg>0 and Duel.SendtoHand(tg,nil,REASON_EFFECT)>0 then Duel.ConfirmCards(1-tp,tg) end
 end
end
