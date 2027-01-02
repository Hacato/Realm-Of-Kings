--Slime of Apophis
local s,id=GetID()
local APOPHIS=0x1c2
function s.initial_effect(c)
 local e1=Effect.CreateEffect(c)
 e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
 e1:SetType(EFFECT_TYPE_ACTIVATE)
 e1:SetCode(EVENT_FREE_CHAIN)
 e1:SetTarget(s.target)
 e1:SetOperation(s.activate)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetCategory(CATEGORY_TOHAND|CATEGORY_SEARCH)
 e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
 e2:SetProperty(EFFECT_FLAG_DELAY)
 e2:SetCode(EVENT_TO_GRAVE)
 e2:SetCountLimit(1,id)
 e2:SetCondition(s.con)
 e2:SetTarget(s.tg)
 e2:SetOperation(s.op)
 c:RegisterEffect(e2)
end
s.listed_names={26905245,10000010}
s.listed_series={APOPHIS}
function s.can(e,tp)
 return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
  and Duel.IsPlayerCanSpecialSummonMonster(tp,id,APOPHIS,TYPE_MONSTER|TYPE_EFFECT,0,3000,10,RACE_AQUA,ATTRIBUTE_WATER,POS_FACEUP_DEFENSE)
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return s.can(e,tp) end
 e:SetLabel(Duel.IsBattlePhase() and 1 or 0)
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
function s.activate(e,tp)
 local c=e:GetHandler()
 if not c:IsRelateToEffect(e) or not s.can(e,tp) then return end
 c:AddMonsterAttribute(TYPE_TRAP|TYPE_EFFECT)
 local ok=Duel.SpecialSummonStep(c,0,tp,tp,true,false,POS_FACEUP_DEFENSE)
 c:AddMonsterAttributeComplete()
 if ok then
  local e1=Effect.CreateEffect(c)
  e1:SetType(EFFECT_TYPE_FIELD)
  e1:SetCode(EFFECT_CANNOT_BE_EFFECT_TARGET)
  e1:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE+EFFECT_FLAG_SET_AVAILABLE)
  e1:SetRange(LOCATION_MZONE)
  e1:SetTargetRange(LOCATION_ONFIELD,0)
  e1:SetTarget(s.limit)
  e1:SetValue(aux.tgoval)
  e1:SetReset(RESET_EVENT|RESETS_STANDARD)
  c:RegisterEffect(e1,true)
  if e:GetLabel()==1 then
   local e2=Effect.CreateEffect(c)
   e2:SetType(EFFECT_TYPE_FIELD)
   e2:SetCode(EFFECT_MUST_ATTACK)
   e2:SetRange(LOCATION_MZONE)
   e2:SetTargetRange(0,LOCATION_MZONE)
   e2:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_BATTLE)
   c:RegisterEffect(e2)
   local e3=e2:Clone()
   e3:SetCode(EFFECT_MUST_ATTACK_MONSTER)
   e3:SetValue(function(e,tc) return tc==e:GetHandler() end)
   c:RegisterEffect(e3)
  end
 end
 Duel.SpecialSummonComplete()
end
function s.limit(e,c) return not c:IsCode(id) end
function s.con(e,tp,eg,ep,ev,re,r,rp)
 local c=e:GetHandler()
 return re and re:IsSpellTrapEffect() and (c:IsReason(REASON_EFFECT) or (c:IsReason(REASON_COST) and re:IsActivated()))
end
function s.thfilter(c)
 return c:IsCode(26905245,10000010) and c:IsAbleToHand()
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil) end
 Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
function s.op(e,tp)
 local g=Duel.GetMatchingGroup(s.thfilter,tp,LOCATION_DECK,0,nil)
 if #g==0 then return end
 local sg=aux.SelectUnselectGroup(g,e,tp,1,2,aux.dncheck,1,tp,HINTMSG_ATOHAND)
 if #sg>0 and Duel.SendtoHand(sg,nil,REASON_EFFECT)>0 then Duel.ConfirmCards(1-tp,sg) end
end
