--Icelyn the Super Assistant
--Original creator supplied card; TCG implementation: Maren Vale
local s,id=GetID()

local ASSIST=0x1a06
local FIRST=RACE_PYRO
local SECOND=RACE_THUNDER
function s.initial_effect(c)
 local e1=Effect.CreateEffect(c)
 e1:SetDescription(aux.Stringid(id,0))
 e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
 e1:SetType(EFFECT_TYPE_IGNITION)
 e1:SetRange(LOCATION_HAND)
 e1:SetCountLimit(1,id)
 e1:SetCondition(s.spcon)
 e1:SetTarget(s.sptg)
 e1:SetOperation(s.spop)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetDescription(aux.Stringid(id,1))
 e2:SetCategory(CATEGORY_DRAW|CATEGORY_TODECK)
 e2:SetType(EFFECT_TYPE_IGNITION)
 e2:SetRange(LOCATION_MZONE)
 e2:SetCountLimit(1,{id,1})
 e2:SetCost(s.cost)
 e2:SetTarget(s.tg)
 e2:SetOperation(s.op)
 c:RegisterEffect(e2)
end
s.listed_series={ASSIST}
function s.spcon(e,tp)
 return Duel.IsExistingMatchingCard(aux.FaceupFilter(Card.IsAttribute,ATTRIBUTE_FIRE),tp,LOCATION_MZONE,0,1,nil)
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

function s.costfilter(c) return c:IsMonster() and c:IsAttribute(ATTRIBUTE_FIRE) and c:IsDiscardable() end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.costfilter,tp,LOCATION_HAND,0,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DISCARD)
 Duel.SendtoGrave(Duel.SelectMatchingCard(tp,s.costfilter,tp,LOCATION_HAND,0,1,1,nil),REASON_COST|REASON_DISCARD)
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsPlayerCanDraw(tp,1) end
 Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end
function s.assistant(c) return c:IsMonster() and c:IsSetCard(ASSIST) end
function s.op(e,tp)
 if Duel.Draw(tp,1,REASON_EFFECT)==0 then return end
 local g=Duel.GetMatchingGroup(s.assistant,tp,LOCATION_GRAVE,0,nil)
 if #g<2 or g:FilterCount(aux.NecroValleyFilter(Card.IsAbleToDeck),nil)~=#g or not Duel.IsPlayerCanDraw(tp) then return end
 if not Duel.SelectYesNo(tp,aux.Stringid(id,1)) then return end
 Duel.BreakEffect()
 Duel.SendtoDeck(g,nil,SEQ_DECKBOTTOM,REASON_EFFECT)
 local ct=g:FilterCount(Card.IsLocation,nil,LOCATION_DECK)
 if ct>1 then Duel.SortDeckbottom(tp,tp,ct) end
 if g:FilterCount(Card.IsLocation,nil,LOCATION_DECK|LOCATION_EXTRA)==#g then
  Duel.BreakEffect()
  Duel.Draw(tp,1,REASON_EFFECT)
 end
end
