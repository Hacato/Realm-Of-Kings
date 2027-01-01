--Ember the Ultra Assistant
--Original creator supplied card; TCG implementation: Maren Vale
local s,id=GetID()

local ASSIST=0x1a06
local FIRST=RACE_AQUA
local SECOND=RACE_THUNDER
function s.initial_effect(c)
 local e1=Effect.CreateEffect(c)
 e1:SetDescription(aux.Stringid(id,0))
 e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
 e1:SetType(EFFECT_TYPE_QUICK_O)
 e1:SetCode(EVENT_FREE_CHAIN)
 e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER|TIMING_MAIN_END)
 e1:SetCost(s.spcost)
 e1:SetRange(LOCATION_HAND)
 e1:SetCountLimit(1,id)
 e1:SetCondition(s.spcon)
 e1:SetTarget(s.sptg)
 e1:SetOperation(s.spop)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetDescription(aux.Stringid(id,1))
 e2:SetCategory(CATEGORY_DRAW|CATEGORY_DECKDES|CATEGORY_TOHAND)
 e2:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O)
 e2:SetCode(EVENT_SUMMON_SUCCESS)
 e2:SetProperty(EFFECT_FLAG_DELAY)
 e2:SetCountLimit(1,{id,1})
 e2:SetTarget(s.tg)
 e2:SetOperation(s.op)
 c:RegisterEffect(e2)
 local e3=e2:Clone()
 e3:SetCode(EVENT_SPSUMMON_SUCCESS)
 e3:SetCondition(s.drcon)
 c:RegisterEffect(e3)
end
s.listed_series={ASSIST}
function s.spcon(e,tp)
 return Duel.IsMainPhase()
end
function s.spfilter(c,e,tp)
 return c:IsAttribute(ATTRIBUTE_FIRE) and c:IsRace(FIRST|SECOND) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.groupcheck(g)
 if #g<=1 then return true end
 if #g~=2 then return false end
 local a,b=g:GetFirst(),nil;b=g:GetNext()
 return (a:IsRace(FIRST) and b:IsRace(SECOND)) or (a:IsRace(SECOND) and b:IsRace(FIRST))
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
 local c=e:GetHandler()
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,tp,LOCATION_HAND)
end
function s.spop(e,tp,eg,ep,ev,re,r,rp)
 local c=e:GetHandler()
 local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
 if ft<1 or not c:IsRelateToEffect(e) or not c:IsCanBeSpecialSummoned(e,0,tp,false,false) then return end
 local sg=Group.FromCards(c)
 if ft>1 and not Duel.IsPlayerAffectedByEffect(tp,CARD_BLUEEYES_SPIRIT) then
  local g=Duel.GetMatchingGroup(s.spfilter,tp,LOCATION_HAND,0,c,e,tp)
  if #g>0 and Duel.SelectYesNo(tp,aux.Stringid(id,0)) then
   local tg=aux.SelectUnselectGroup(g,e,tp,1,math.min(2,ft-1),s.groupcheck,1,tp,HINTMSG_SPSUMMON)
   if tg then sg:Merge(tg) end
  end
 end
 Duel.SpecialSummon(sg,0,tp,tp,false,false,POS_FACEUP)
end

function s.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
 local c=e:GetHandler()
 if chk==0 then return Duel.IsExistingMatchingCard(Card.IsDiscardable,tp,LOCATION_HAND,0,1,c) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DISCARD)
 Duel.SendtoGrave(Duel.SelectMatchingCard(tp,Card.IsDiscardable,tp,LOCATION_HAND,0,1,1,c),REASON_COST|REASON_DISCARD)
end
function s.drcon(e,tp,eg,ep,ev,re,r,rp)
 local c=e:GetHandler()
 local te=c:GetReasonEffect()
 return te and te:IsMonsterEffect() and te:GetHandler():IsAttribute(ATTRIBUTE_FIRE)
end
function s.assistant(c) return c:IsMonster() and c:IsSetCard(ASSIST) and c:IsRace(RACE_PYRO) end
function s.fire(c) return c:IsLocation(LOCATION_GRAVE) and c:IsMonster() and c:IsAttribute(ATTRIBUTE_FIRE) and c:IsAbleToHand() end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsPlayerCanDraw(tp,1) end
 Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
 Duel.SetPossibleOperationInfo(0,CATEGORY_DECKDES,nil,0,tp,2)
 Duel.SetPossibleOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
function s.op(e,tp)
 if Duel.Draw(tp,1,REASON_EFFECT)==0 then return end
 if not Duel.IsExistingMatchingCard(s.assistant,tp,LOCATION_GRAVE,0,1,nil) or not Duel.IsPlayerCanDiscardDeck(tp,2) or not Duel.SelectYesNo(tp,aux.Stringid(id,1)) then return end
 Duel.BreakEffect()
 Duel.DiscardDeck(tp,2,REASON_EFFECT)
 local g=Duel.GetOperatedGroup()
 if g:FilterCount(Card.IsLocation,nil,LOCATION_GRAVE)~=2 then return end
 local hg=g:Filter(aux.NecroValleyFilter(s.fire),nil)
 if #hg>0 then
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
  Duel.SendtoHand(hg:Select(tp,1,1,nil),nil,REASON_EFFECT)
 end
end
