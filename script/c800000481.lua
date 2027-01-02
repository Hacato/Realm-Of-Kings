--Astral Accord — First Contact Protocol
-- Original design: Astra Hacato; implementation: Maren Vale
local s,id=GetID()
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetDescription(aux.Stringid(id,0))
 e:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH+CATEGORY_TOGRAVE)
 e:SetType(EFFECT_TYPE_ACTIVATE)
 e:SetCode(EVENT_FREE_CHAIN)
 e:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
 e:SetCost(s.cost)
 e:SetTarget(s.tg)
 e:SetOperation(s.op)
 c:RegisterEffect(e)
 Duel.AddCustomActivityCounter(id,ACTIVITY_SPSUMMON,s.allowed)
end
s.listed_series={0x1a04}
s.listed_names={800000480}
function s.allowed(c) return not c:IsSummonLocation(LOCATION_EXTRA) or (c:IsRace(RACE_CYBERSE) and c:IsType(TYPE_LINK|TYPE_SYNCHRO)) end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.GetCustomActivityCount(id,tp,ACTIVITY_SPSUMMON)==0 end
 local e1=Effect.CreateEffect(e:GetHandler())
 e1:SetType(EFFECT_TYPE_FIELD)
 e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_OATH)
 e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
 e1:SetTargetRange(1,0)
 e1:SetTarget(function(e,c) return c:IsLocation(LOCATION_EXTRA) and not (c:IsRace(RACE_CYBERSE) and c:IsType(TYPE_SYNCHRO|TYPE_LINK)) end)
 e1:SetReset(RESET_PHASE|PHASE_END)
 Duel.RegisterEffect(e1,tp)
 aux.addTempLizardCheck(e:GetHandler(),tp,function(e,c) return not (c:IsOriginalRace(RACE_CYBERSE) and c:IsOriginalType(TYPE_LINK|TYPE_SYNCHRO)) end)
end
function s.th(c) return c:IsMonster() and c:IsSetCard(0x1a04) and c:IsAbleToHand() end
function s.send(c,code) return c:IsMonster() and c:IsSetCard(0x1a04) and not c:IsCode(code) and c:IsAbleToGrave() end
function s.obs(c) return c:IsFaceup() and c:IsCode(800000480) end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.th,tp,LOCATION_DECK,0,1,nil) end
 Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
 Duel.SetPossibleOperationInfo(0,CATEGORY_TOGRAVE,nil,1,tp,LOCATION_DECK)
end
function s.op(e,tp)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
 local tc=Duel.SelectMatchingCard(tp,s.th,tp,LOCATION_DECK,0,1,1,nil):GetFirst()
 if not tc or Duel.SendtoHand(tc,nil,REASON_EFFECT)==0 or not tc:IsLocation(LOCATION_HAND) then return end
 Duel.ConfirmCards(1-tp,tc)
 if Duel.IsExistingMatchingCard(s.obs,tp,LOCATION_SZONE,0,1,nil) and Duel.IsExistingMatchingCard(s.send,tp,LOCATION_DECK,0,1,nil,tc:GetCode()) and Duel.SelectYesNo(tp,aux.Stringid(id,0)) then
  Duel.BreakEffect()
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
  local g=Duel.SelectMatchingCard(tp,s.send,tp,LOCATION_DECK,0,1,1,nil,tc:GetCode())
  Duel.SendtoGrave(g,REASON_EFFECT)
 end
end
