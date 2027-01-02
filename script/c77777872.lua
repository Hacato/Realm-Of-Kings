--Psyber-Freefall
Duel.LoadScript("psyber-utility.lua")
local s,id=GetID()
local p=Psyber
function s.initial_effect(c)
 local e=p.effect(c,0,EFFECT_TYPE_ACTIVATE,EVENT_FREE_CHAIN,nil,nil,CATEGORY_TOHAND|CATEGORY_SEARCH|CATEGORY_TODECK,nil,nil,s.cost,s.tg,s.op)
 e:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.CheckLPCost(tp,1000) end
 Duel.PayLPCost(tp,1000)
end
function s.th(c) return p.card(c) and not c:IsCode(id) and c:IsAbleToHand() end
function s.shuffle(c) return c:IsFaceup() and p.card(c) and c:IsAbleToDeck() end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.th,tp,LOCATION_DECK,0,1,nil) end
 Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
function s.op(e,tp)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
 local g=Duel.SelectMatchingCard(tp,s.th,tp,LOCATION_DECK,0,1,1,nil)
 if #g==0 or Duel.SendtoHand(g,nil,REASON_EFFECT)==0 then return end
 Duel.ConfirmCards(1-tp,g)
 if Duel.IsExistingMatchingCard(s.shuffle,tp,LOCATION_REMOVED,0,1,nil) and Duel.SelectYesNo(tp,aux.Stringid(id,1)) then
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
  local sg=Duel.SelectMatchingCard(tp,s.shuffle,tp,LOCATION_REMOVED,0,1,3,nil)
  Duel.SendtoDeck(sg,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
 end
end
