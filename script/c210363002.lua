--Space Megatron
local s,id=GetID()
Duel.LoadScript("dark-machine-coin.lua")
function s.initial_effect(c)
 local e1=Effect.CreateEffect(c)
 e1:SetDescription(aux.Stringid(id,0))
 e1:SetCategory(CATEGORY_DESTROY)
 e1:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_TRIGGER_F)
 e1:SetCode(EVENT_PHASE|PHASE_END)
 e1:SetRange(LOCATION_MZONE)
 e1:SetCountLimit(1)
 e1:SetCondition(s.descon1)
 e1:SetTarget(s.destg1)
 e1:SetOperation(s.desop1)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetDescription(aux.Stringid(id,1))
 e2:SetCategory(CATEGORY_TOHAND|CATEGORY_SEARCH)
 e2:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O)
 e2:SetProperty(EFFECT_FLAG_DELAY)
 e2:SetCode(EVENT_SUMMON_SUCCESS)
 e2:SetCountLimit(1,id)
 e2:SetTarget(s.thtg)
 e2:SetOperation(s.thop)
 c:RegisterEffect(e2)
 local e3=e2:Clone()
 e3:SetCode(EVENT_SPSUMMON_SUCCESS)
 c:RegisterEffect(e3)
 local e4=Effect.CreateEffect(c)
 e4:SetDescription(aux.Stringid(id,2))
 e4:SetCategory(CATEGORY_COIN|CATEGORY_DESTROY|CATEGORY_TOHAND)
 e4:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O)
 e4:SetProperty(EFFECT_FLAG_DAMAGE_STEP|EFFECT_FLAG_DELAY)
 e4:SetCode(EVENT_TO_GRAVE)
 e4:SetCountLimit(1,{id,1})
 e4:SetCondition(s.descon2)
 e4:SetTarget(s.destg2)
 e4:SetOperation(s.desop2)
 c:RegisterEffect(e4)
end
s.toss_coin=true
s.listed_names={3113667}
function s.filter(c) return c:IsFaceup() and c:IsAttribute(ATTRIBUTE_DARK) and c:IsRace(RACE_MACHINE) end
function s.descon1(e) return not Duel.IsExistingMatchingCard(s.filter,e:GetHandlerPlayer(),LOCATION_MZONE,0,1,e:GetHandler()) end
function s.destg1(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return true end
 Duel.SetOperationInfo(0,CATEGORY_DESTROY,e:GetHandler(),1,0,0)
end
function s.desop1(e)
 local c=e:GetHandler()
 if c:IsRelateToEffect(e) then Duel.Destroy(c,REASON_EFFECT) end
end
function s.thfilter(c,fc)
 return c:IsMonster() and (c.toss_coin or (fc and c:IsAttribute(ATTRIBUTE_DARK) and c:IsRace(RACE_MACHINE))) and c:IsAbleToHand()
end
function s.fieldcond(c) return c:IsFaceup() and c:IsCode(3113667) end
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
 local fc=Duel.IsExistingMatchingCard(s.fieldcond,tp,LOCATION_FZONE,0,1,nil)
 if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil,fc) end
 Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
function s.thop(e,tp)
 local fc=Duel.IsExistingMatchingCard(s.fieldcond,tp,LOCATION_FZONE,0,1,nil)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
 local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil,fc)
 if #g>0 and Duel.SendtoHand(g,nil,REASON_EFFECT)>0 then Duel.ConfirmCards(1-tp,g) end
end
function s.descon2(e)
 local c=e:GetHandler()
 return c:IsReason(REASON_EFFECT) and c:IsReason(REASON_DESTROY)
end
function s.destg2(e,tp,eg,ep,ev,re,r,rp,chk)
 --Two heads can recover this card even when nothing is on the field.
 if chk==0 then return true end
 Duel.SetOperationInfo(0,CATEGORY_COIN,nil,0,tp,2)
 Duel.SetPossibleOperationInfo(0,CATEGORY_DESTROY,nil,0,0,0)
 Duel.SetPossibleOperationInfo(0,CATEGORY_TOHAND,e:GetHandler(),1,tp,LOCATION_GRAVE)
end
function s.desop2(e,tp)
 local ct=DarkMachine.Heads(DarkMachine.Coin(e,tp,2,true,false))
 local g=Duel.GetMatchingGroup(aux.TRUE,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,nil)
 if ct>0 and #g>0 then
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
  local sg=g:Select(tp,0,math.min(ct,#g),nil)
  if #sg>0 then Duel.HintSelection(sg) Duel.Destroy(sg,REASON_EFFECT) end
 end
 local c=e:GetHandler()
 if ct==2 and c:IsRelateToEffect(e) and c:IsLocation(LOCATION_GRAVE) and c:IsAbleToHand() and aux.NecroValleyFilter(aux.TRUE)(c) then
  Duel.BreakEffect()
  Duel.SendtoHand(c,nil,REASON_EFFECT)
 end
end
