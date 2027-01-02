--Worm Alpha Zeta
local s,id=GetID()
s.listed_series={0x3e}
function s.initial_effect(c)
 c:EnableReviveLimit()
 Link.AddProcedure(c,s.matfilter,1,1)
 local e1=Effect.CreateEffect(c)
 e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH+CATEGORY_TOGRAVE+CATEGORY_SUMMON)
 e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
 e1:SetCode(EVENT_SPSUMMON_SUCCESS)
 e1:SetProperty(EFFECT_FLAG_DELAY)
 e1:SetCountLimit(1,id)
 e1:SetCondition(function(e) return e:GetHandler():IsSummonType(SUMMON_TYPE_LINK) end)
 e1:SetTarget(s.thtg)
 e1:SetOperation(s.thop)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetCategory(CATEGORY_POSITION)
 e2:SetType(EFFECT_TYPE_QUICK_O)
 e2:SetCode(EVENT_FREE_CHAIN)
 e2:SetRange(LOCATION_GRAVE)
 e2:SetHintTiming(0,TIMING_MAIN_END)
 e2:SetCountLimit(1,{id,1})
 e2:SetCost(aux.bfgcost)
 e2:SetTarget(s.postg)
 e2:SetOperation(s.posop)
 c:RegisterEffect(e2)
end
function s.matfilter(c,sc,st,tp)
 return not c:IsLinkMonster() and c:IsRace(RACE_REPTILE,sc,st,tp)
end
function s.thfilter(c)
 return c:IsSetCard(0x3e) and c:IsAbleToHand() and ((c:IsMonster() and c:IsRace(RACE_REPTILE)) or c:IsSpellTrap())
end
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil) end
 Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
function s.stfilter(c)
 return c:IsRace(RACE_REPTILE) and c:CanSummonOrSet(true,nil)
end
function s.potential(c,tp,sc)
 if not c:IsRace(RACE_REPTILE) or not c:IsSummonableCard() then return false end
 local mg=Duel.GetFieldGroup(tp,LOCATION_MZONE,0)
 mg:RemoveCard(sc)
 local req,max=c:GetTributeRequirement()
 -- Standard tribute routes and alternate one-tribute Worm King/Queen rely
 -- on the native summon availability after removal.
 if c:CanSummonOrSet(true,nil) then
  if not sc:IsLocation(LOCATION_MZONE) then return true end
  if req==0 then return true end
  if Duel.CheckTribute(c,req,max,mg,tp) then return true end
  if c:IsCode(10026986,81254059) and Duel.CheckTribute(c,1,1,mg:Filter(s.worm,nil),tp) then return true end
 end
 if sc:IsLocation(LOCATION_MZONE) and req==0 and Duel.GetMZoneCount(tp,sc)>0 then
  return Duel.IsPlayerCanSummon(tp,SUMMON_TYPE_NORMAL,c) or Duel.CanPlayerSetMonster(tp,SUMMON_TYPE_NORMAL,c)
 end
 return false
end
function s.sendfilter(c,tp)
 return c:IsRace(RACE_REPTILE) and c:IsAbleToGrave() and (c:IsLocation(LOCATION_HAND) or c:IsFaceup())
  and Duel.IsExistingMatchingCard(s.potential,tp,LOCATION_HAND,0,1,c,tp,c)
end
function s.thop(e,tp,eg,ep,ev,re,r,rp)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
 local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil)
 if #g==0 or Duel.SendtoHand(g,nil,REASON_EFFECT)==0 or not g:GetFirst():IsLocation(LOCATION_HAND) then return end
 Duel.ConfirmCards(1-tp,g)
 local sg=Duel.GetMatchingGroup(s.sendfilter,tp,LOCATION_HAND+LOCATION_MZONE,0,nil,tp)
 if #sg==0 or not Duel.SelectYesNo(tp,aux.Stringid(id,0)) then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
 local tc=sg:Select(tp,1,1,nil)
 if Duel.SendtoGrave(tc,REASON_EFFECT)==0 or not tc:GetFirst():IsLocation(LOCATION_GRAVE) then return end
 Duel.BreakEffect()
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SUMMON)
 local sc=Duel.SelectMatchingCard(tp,s.stfilter,tp,LOCATION_HAND,0,1,1,nil):GetFirst()
 if sc then Duel.SummonOrSet(tp,sc,true,nil) end
end
function s.posfilter(c) return c:IsRace(RACE_REPTILE) and c:IsCanChangePosition() end
function s.worm(c) return c:IsFaceup() and c:IsRace(RACE_REPTILE) and c:IsSetCard(0x3e) end
function s.postg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.posfilter,tp,LOCATION_MZONE,0,1,nil) end
 Duel.SetOperationInfo(0,CATEGORY_POSITION,nil,1,tp,LOCATION_MZONE)
end
function s.posop(e,tp,eg,ep,ev,re,r,rp)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_POSCHANGE)
 local g=Duel.SelectMatchingCard(tp,s.posfilter,tp,LOCATION_MZONE,0,1,1,nil)
 if #g==0 or Duel.ChangePosition(g,POS_FACEUP_DEFENSE,POS_FACEUP_ATTACK,POS_FACEUP_ATTACK,POS_FACEUP_ATTACK)==0 then return end
 local e1=Effect.CreateEffect(e:GetHandler())
 e1:SetType(EFFECT_TYPE_FIELD)
 e1:SetCode(EFFECT_IMMUNE_EFFECT)
 e1:SetTargetRange(LOCATION_MZONE,0)
 e1:SetTarget(aux.TargetBoolFunction(Card.IsRace,RACE_REPTILE))
 e1:SetCondition(function(e) return Duel.IsExistingMatchingCard(s.worm,e:GetHandlerPlayer(),LOCATION_MZONE,0,1,nil) end)
 e1:SetValue(function(e,re) return re:GetOwnerPlayer()~=e:GetHandlerPlayer() end)
 e1:SetReset(RESET_PHASE+PHASE_END)
 Duel.RegisterEffect(e1,tp)
end
