-- KNSB Aqua Purification
local s,id=GetID()
Duel.LoadScript('rok-knsb.lua')
local k=ROK_KNSB
function s.initial_effect(c)
 k.init(c)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_ACTIVATE)
 e:SetCode(EVENT_FREE_CHAIN)
 e:SetCategory(CATEGORY_ATKCHANGE+CATEGORY_RECOVER+CATEGORY_TOHAND+CATEGORY_SEARCH)
 e:SetTarget(function(e,tp,eg,ep,ev,re,r,rp,chk)
  local n=math.max(0,1000-500*Duel.GetFlagEffect(tp,k.PURE))
  if chk==0 then return n>0 or Duel.IsExistingMatchingCard(Card.IsAttackPos,tp,0,LOCATION_MZONE,1,nil) end
  e:SetCategory(CATEGORY_ATKCHANGE+CATEGORY_RECOVER)
  if n>0 then
   Duel.SetOperationInfo(0,CATEGORY_RECOVER,nil,0,tp,n)
   if Duel.IsExistingMatchingCard(aux.FaceupFilter(Card.IsRace,RACE_SPELLCASTER),tp,LOCATION_MZONE,0,1,nil) and Duel.IsExistingMatchingCard(k.spell,tp,LOCATION_DECK,0,1,nil) then
    e:SetCategory(CATEGORY_ATKCHANGE+CATEGORY_RECOVER+CATEGORY_TOHAND+CATEGORY_SEARCH)
    Duel.SetPossibleOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
   end
  end
 end)
 e:SetOperation(s.op)
 c:RegisterEffect(e)
end
function s.op(e,tp)
 local g=Duel.GetMatchingGroup(Card.IsAttackPos,tp,0,LOCATION_MZONE,nil)
 for tc in aux.Next(g) do k.changeatk(tc,e:GetHandler(),-500) end
 local n=math.max(0,1000-500*Duel.GetFlagEffect(tp,k.PURE))
 if n>0 and Duel.Recover(tp,n,REASON_EFFECT)>0 and Duel.IsExistingMatchingCard(aux.FaceupFilter(Card.IsRace,RACE_SPELLCASTER),tp,LOCATION_MZONE,0,1,nil) and Duel.IsExistingMatchingCard(k.spell,tp,LOCATION_DECK,0,1,nil) and Duel.SelectYesNo(tp,aux.Stringid(id,0)) then
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
  local sg=Duel.SelectMatchingCard(tp,k.spell,tp,LOCATION_DECK,0,1,1,nil)
  Duel.SendtoHand(sg,nil,REASON_EFFECT) Duel.ConfirmCards(1-tp,sg)
 end
end
