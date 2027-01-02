--Liquid Oxygeddon
--Original MasterQuestMaster
local s,id=GetID()
Duel.LoadScript("chemical-utility.lua")
local OXY=58071123
function s.initial_effect(c)
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_SINGLE)
 e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
 e1:SetCode(EFFECT_CHANGE_CODE)
 e1:SetRange(LOCATION_HAND|LOCATION_GRAVE)
 e1:SetValue(OXY)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetType(EFFECT_TYPE_SINGLE)
 e2:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
 e2:SetRange(LOCATION_MZONE)
 e2:SetCode(EFFECT_SET_ATTACK_FINAL)
 e2:SetCondition(s.atkcon)
 e2:SetValue(function(e,c) return c:GetAttack()*2 end)
 c:RegisterEffect(e2)
 local e3=Effect.CreateEffect(c)
 e3:SetDescription(aux.Stringid(id,0))
 e3:SetCategory(CATEGORY_DESTROY|CATEGORY_DAMAGE|CATEGORY_SEARCH|CATEGORY_TOHAND)
 e3:SetType(EFFECT_TYPE_QUICK_O)
 e3:SetCode(EVENT_FREE_CHAIN)
 e3:SetProperty(EFFECT_FLAG_CARD_TARGET)
 e3:SetRange(LOCATION_HAND)
 e3:SetCountLimit(1,id)
 e3:SetCost(Cost.SelfDiscard)
 e3:SetTarget(s.destg)
 e3:SetOperation(s.desop)
 c:RegisterEffect(e3)
end
s.listed_names={OXY}
s.listed_series={SET_BONDING}
function s.atkcon(e)
 local ph=Duel.GetCurrentPhase()
 local bc=e:GetHandler():GetBattleTarget()
 return (ph==PHASE_DAMAGE or ph==PHASE_DAMAGE_CAL) and bc and bc:IsFaceup() and (bc:IsAttribute(ATTRIBUTE_FIRE) or bc:IsRace(RACE_PYRO))
end
function s.desfilter(c)
 return c:IsFaceup() and (c:IsAttribute(ATTRIBUTE_FIRE) or c:IsRace(RACE_PYRO|RACE_DINOSAUR))
end
function s.destg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return chkc:IsLocation(LOCATION_MZONE) and s.desfilter(chkc) end
 if chk==0 then return Duel.IsExistingTarget(s.desfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
 local g=Duel.SelectTarget(tp,s.desfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil)
 Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
 Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,PLAYER_ALL,800)
end
function s.thfilter(c) return c:IsSetCard(SET_BONDING) and c:IsType(TYPE_SPELL|TYPE_TRAP) and c:IsAbleToHand() end
function s.monfilter(c,sc) return c:IsMonster() and ChemicalCost.ListsMonster(sc,c:GetCode()) and c:IsAbleToHand() end
function s.desop(e,tp)
 local tc=Duel.GetFirstTarget()
 if not tc or not tc:IsRelateToEffect(e) or Duel.Destroy(tc,REASON_EFFECT)==0 then return end
 Duel.Damage(tp,800,REASON_EFFECT,true)
 Duel.Damage(1-tp,800,REASON_EFFECT,true)
 Duel.RDComplete()
 if Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil) and Duel.SelectYesNo(tp,aux.Stringid(id,1)) then
  Duel.BreakEffect()
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
  local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil)
  if #g==0 or Duel.SendtoHand(g,nil,REASON_EFFECT)==0 or not g:GetFirst():IsLocation(LOCATION_HAND) then return end
  local sc=g:GetFirst()
  Duel.ConfirmCards(1-tp,g)
  if Duel.IsExistingMatchingCard(s.monfilter,tp,LOCATION_DECK,0,1,nil,sc) and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then
   Duel.BreakEffect()
   Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
   local sg=Duel.SelectMatchingCard(tp,s.monfilter,tp,LOCATION_DECK,0,1,1,nil,sc)
   if #sg>0 and Duel.SendtoHand(sg,nil,REASON_EFFECT)>0 then Duel.ConfirmCards(1-tp,sg) end
  end
 end
end
