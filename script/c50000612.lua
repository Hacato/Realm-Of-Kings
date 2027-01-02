--Princess Toadstool, Peach
local s,id=GetID()
function s.initial_effect(c)
 c:EnableReviveLimit()
 Link.AddProcedure(c,nil,3,3,s.matcheck)
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_FIELD)
 e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
 e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
 e1:SetRange(LOCATION_MZONE)
 e1:SetTargetRange(1,0)
 e1:SetTarget(function(e,tc) return tc:IsRace(RACE_SPELLCASTER) end)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetType(EFFECT_TYPE_SINGLE)
 e2:SetCode(EFFECT_CANNOT_BE_EFFECT_TARGET)
 e2:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
 e2:SetRange(LOCATION_MZONE)
 e2:SetCondition(function(e) return e:GetHandler():IsLinked() end)
 e2:SetValue(aux.tgoval)
 c:RegisterEffect(e2)
 local e3=Effect.CreateEffect(c)
 e3:SetDescription(aux.Stringid(id,0))
 e3:SetCategory(CATEGORY_DISABLE+CATEGORY_DRAW)
 e3:SetType(EFFECT_TYPE_QUICK_O)
 e3:SetCode(EVENT_FREE_CHAIN)
 e3:SetProperty(EFFECT_FLAG_CARD_TARGET)
 e3:SetRange(LOCATION_MZONE)
 e3:SetCost(s.cost)
 e3:SetTarget(s.target)
 e3:SetOperation(s.operation)
 c:RegisterEffect(e3)
 local e4=Effect.CreateEffect(c)
 e4:SetDescription(aux.Stringid(id,1))
 e4:SetCategory(CATEGORY_SPECIAL_SUMMON)
 e4:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
 e4:SetCode(EVENT_CHAIN_SOLVED)
 e4:SetProperty(EFFECT_FLAG_DELAY)
 e4:SetRange(LOCATION_MZONE)
 e4:SetCountLimit(1,id)
 e4:SetCondition(s.spcon)
 e4:SetTarget(s.sptg)
 e4:SetOperation(s.spop)
 c:RegisterEffect(e4)
end
s.listed_names={50000611}
function s.matcheck(g,lc,tp)
 return g:GetClassCount(Card.GetRace,lc,SUMMON_TYPE_LINK,tp)==#g
end
function s.cfilter(c,tp,lg)
 return lg:IsContains(c) and c:IsControler(tp) and (not c:IsType(TYPE_LINK) or c:GetLink()<=1 or Duel.IsPlayerCanDraw(tp,c:GetLink()-1))
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 local c=e:GetHandler()
 local lg=c:GetLinkedGroup()
 if chk==0 then return Duel.CheckReleaseGroupCost(tp,s.cfilter,1,false,nil,nil,tp,lg) end
 local g=Duel.SelectReleaseGroupCost(tp,s.cfilter,1,1,false,nil,nil,tp,lg)
 local tc=g:GetFirst()
 e:SetLabel(tc and tc:IsType(TYPE_LINK) and math.max(0,tc:GetLink()-1) or 0)
 Duel.Release(g,REASON_COST)
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return chkc:IsOnField() and chkc:IsControler(1-tp) and chkc:IsNegatable() end
 if chk==0 then return Duel.IsExistingTarget(Card.IsNegatable,tp,0,LOCATION_ONFIELD,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)
 local g=Duel.SelectTarget(tp,Card.IsNegatable,tp,0,LOCATION_ONFIELD,1,1,nil)
 Duel.SetOperationInfo(0,CATEGORY_DISABLE,g,1,0,0)
 if e:GetLabel()>0 then Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,e:GetLabel()) end
end
function s.operation(e,tp,eg,ep,ev,re,r,rp)
 local tc=Duel.GetFirstTarget()
 if not tc or not tc:IsRelateToEffect(e) or not tc:IsFaceup() or not tc:IsCanBeDisabledByEffect(e) then return end
 Duel.NegateRelatedChain(tc,RESET_TURN_SET)
 local e1=Effect.CreateEffect(e:GetHandler())
 e1:SetType(EFFECT_TYPE_SINGLE)
 e1:SetCode(EFFECT_DISABLE)
 e1:SetReset(RESET_EVENT|RESETS_STANDARD)
 tc:RegisterEffect(e1)
 local e2=e1:Clone()
 e2:SetCode(EFFECT_DISABLE_EFFECT)
 tc:RegisterEffect(e2)
 if tc:IsType(TYPE_TRAPMONSTER) then
  local e3=e1:Clone()
  e3:SetCode(EFFECT_DISABLE_TRAPMONSTER)
  tc:RegisterEffect(e3)
 end
 if e:GetLabel()>0 then Duel.BreakEffect() Duel.Draw(tp,e:GetLabel(),REASON_EFFECT) end
end
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
 return rp==tp and re:IsHasType(EFFECT_TYPE_ACTIVATE) and re:GetHandler():IsCode(50000611)
end
function s.spfilter(c,e,tp,zone)
 return c:IsMonster() and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP,tp,zone)
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
 local zone=e:GetHandler():GetLinkedZone(tp)
 if chk==0 then return zone~=0 and Duel.GetLocationCount(tp,LOCATION_MZONE,tp,LOCATION_REASON_TOFIELD,zone)>0
  and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_GRAVE,0,1,nil,e,tp,zone) end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE)
end
function s.spop(e,tp,eg,ep,ev,re,r,rp)
 local c=e:GetHandler()
 if not c:IsRelateToEffect(e) or not c:IsFaceup() then return end
 local zone=c:GetLinkedZone(tp)
 if zone==0 or Duel.GetLocationCount(tp,LOCATION_MZONE,tp,LOCATION_REASON_TOFIELD,zone)<=0 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local tc=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_GRAVE,0,1,1,nil,e,tp,zone):GetFirst()
 if tc then Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP,zone) end
end
