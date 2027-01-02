-- NGNL Incidental Bet
local s,id=GetID()
s.listed_series={0x994}
s.roll_dice=true
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetCategory(CATEGORY_DICE|CATEGORY_TOHAND|CATEGORY_SEARCH|CATEGORY_TOGRAVE)
 e:SetType(EFFECT_TYPE_ACTIVATE)
 e:SetCode(EVENT_FREE_CHAIN)
 e:SetProperty(EFFECT_FLAG_CARD_TARGET)
 e:SetTarget(s.target)
 e:SetOperation(s.operation)
 c:RegisterEffect(e)
end
function s.filter(c)
 return c:IsFaceup() and c:IsSetCard(0x994)
end
function s.search(c)
 return c:IsSetCard(0x994) and c:IsMonster() and c:IsAbleToHand() and (not c:IsLocation(LOCATION_EXTRA) or c:IsFaceup())
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_PZONE) and s.filter(chkc) end
 if chk==0 then return Duel.IsExistingTarget(s.filter,tp,LOCATION_PZONE,0,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)
 Duel.SelectTarget(tp,s.filter,tp,LOCATION_PZONE,0,1,1,nil)
 Duel.SetOperationInfo(0,CATEGORY_DICE,nil,0,tp,1)
end
function s.operation(e,tp)
 local d=Duel.TossDice(tp,1)
 local tc=Duel.GetFirstTarget()
 if not tc or not tc:IsRelateToEffect(e) or not tc:IsLocation(LOCATION_PZONE) then return end
 local oldl,oldr=tc:GetLeftScale(),tc:GetRightScale()
 local opt=Duel.SelectOption(tp,aux.Stringid(id,1),aux.Stringid(id,2))
 local v=opt==0 and d or -d
 local e1=Effect.CreateEffect(e:GetHandler())
 e1:SetType(EFFECT_TYPE_SINGLE)
 e1:SetCode(EFFECT_UPDATE_LSCALE)
 e1:SetValue(v)
 e1:SetReset(RESET_EVENT|RESETS_STANDARD)
 tc:RegisterEffect(e1)
 local e2=e1:Clone()
 e2:SetCode(EFFECT_UPDATE_RSCALE)
 tc:RegisterEffect(e2)
 if tc:GetLeftScale()==oldl and tc:GetRightScale()==oldr then return end
 if Duel.IsExistingMatchingCard(s.search,tp,LOCATION_DECK|LOCATION_EXTRA,0,1,nil) and Duel.SelectYesNo(tp,aux.Stringid(id,3)) then
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
  local g=Duel.SelectMatchingCard(tp,s.search,tp,LOCATION_DECK|LOCATION_EXTRA,0,1,1,nil)
  if #g>0 and Duel.SendtoHand(g,nil,REASON_EFFECT)>0 then
   Duel.ConfirmCards(1-tp,g)
   Duel.DiscardDeck(tp,1,REASON_EFFECT)
  end
 end
end
