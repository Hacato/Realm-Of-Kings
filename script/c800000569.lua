--First Welcome Labrynth
--Original design: Slacker Magician; English implementation: Maren Vale
local s,id=GetID()
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetDescription(aux.Stringid(id,0))
 e:SetType(EFFECT_TYPE_ACTIVATE)
 e:SetCode(EVENT_SUMMON_SUCCESS)
 e:SetCategory(CATEGORY_SET|CATEGORY_TOHAND)
 e:SetCondition(s.con)
 e:SetTarget(s.tg)
 e:SetOperation(s.op)
 c:RegisterEffect(e)
 local e2=e:Clone()
 e2:SetCode(EVENT_SPSUMMON_SUCCESS)
 c:RegisterEffect(e2)
end
s.listed_series={SET_LABRYNTH,SET_WELCOME_LABRYNTH}
function s.fnd(c) return c:IsFaceup() and c:IsRace(RACE_FIEND) end
function s.player(c,p) return c:GetSummonPlayer()==p end
function s.con(e,tp,eg,ep,ev,re,r,rp)
 local p=Duel.GetTurnPlayer()
 local a,b=Duel.GetActivityCount(p,ACTIVITY_NORMALSUMMON,ACTIVITY_SPSUMMON)
 return a+b==1 and eg:IsExists(s.player,1,nil,p) and Duel.IsExistingMatchingCard(s.fnd,tp,LOCATION_MZONE,0,1,nil)
end
function s.setfilter(c) return c:IsNormalTrap() and c:IsSetCard(SET_WELCOME_LABRYNTH) and not c:IsCode(id) and c:IsSSetable() end
function s.backfilter(c,p) return c:IsLocation(LOCATION_MZONE) and c:GetSummonPlayer()==p and c:IsAbleToHand() end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if Duel.IsTurnPlayer(tp) then
  if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0 and Duel.IsExistingMatchingCard(s.setfilter,tp,LOCATION_DECK,0,1,nil) end
  Duel.SetOperationInfo(0,CATEGORY_SET,nil,1,tp,LOCATION_DECK)
 else
  if chk==0 then return eg:IsExists(s.backfilter,1,nil,1-tp) end
  Duel.SetOperationInfo(0,CATEGORY_TOHAND,eg,#eg,0,0)
 end
end
function s.op(e,tp,eg)
 if Duel.IsTurnPlayer(tp) then
  if Duel.GetLocationCount(tp,LOCATION_SZONE)>0 then
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)
    local g=Duel.SelectMatchingCard(tp,s.setfilter,tp,LOCATION_DECK,0,1,1,nil)
    if #g>0 then Duel.SSet(tp,g) end
  end
 else
  local g=eg:Filter(s.backfilter,nil,1-tp)
  if #g>0 then Duel.SendtoHand(g,nil,REASON_EFFECT) end
 end
 aux.WelcomeLabrynthTrapDestroyOperation(e,tp)
end
