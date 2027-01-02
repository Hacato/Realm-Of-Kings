-- Dondozo – Tatsugiri Loyal
-- setcode: 0x24A2

local s,id=GetID()

function s.initial_effect(c)

	--Quick Effect: reveal and Normal Summon without Tribute
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SUMMON)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetRange(LOCATION_HAND)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER_E)
	e1:SetCountLimit(1,{id,1})
	e1:SetCondition(s.nscon)
	e1:SetCost(s.nscost)
 e1:SetTarget(s.nstg)
 e1:SetOperation(s.nsop)
	c:RegisterEffect(e1)

	--Search Tatsugiri (Normal Summon)
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_SUMMON_SUCCESS)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCountLimit(1,id)
	e2:SetTarget(s.thtg)
	e2:SetOperation(s.thop)
	c:RegisterEffect(e2)

	--Search Tatsugiri (Special Summon)
	local e3=e2:Clone()
	e3:SetCode(EVENT_SPSUMMON_SUCCESS)
	e3:SetCountLimit(1,id)
	c:RegisterEffect(e3)

end

--Condition
function s.nscon(e,tp,eg,ep,ev,re,r,rp)
	return Duel.GetFieldGroupCount(tp,LOCATION_MZONE,0)==0
end

function s.nscost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return not e:GetHandler():IsPublic() end
 Duel.ConfirmCards(1-tp,e:GetHandler())
end
function s.proc(c)
 local te=Effect.CreateEffect(c)
 te:SetType(EFFECT_TYPE_SINGLE)
 te:SetCode(EFFECT_SUMMON_PROC)
 te:SetProperty(EFFECT_FLAG_UNCOPYABLE)
 te:SetCondition(function(e,c,minc) return c==nil or minc==0 end)
 te:SetReset(RESETS_STANDARD_PHASE_END)
 c:RegisterEffect(te)
 return te
end
function s.nstg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then
  local c=e:GetHandler()
  if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return false end
  local te=s.proc(c)
  local res=c:IsSummonable(true,te)
  te:Reset()
  return res
 end
 Duel.SetOperationInfo(0,CATEGORY_SUMMON,e:GetHandler(),1,tp,LOCATION_HAND)
end
function s.nsop(e,tp)
 local c=e:GetHandler()
 if not c:IsRelateToEffect(e) or not c:IsLocation(LOCATION_HAND) or Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
 local te=s.proc(c)
 if not c:IsSummonable(true,te) then te:Reset() return end
 te:SetOperation(function(e,tp,eg,ep,ev,re,r,rp,sc)
  local le=Effect.CreateEffect(sc)
  le:SetType(EFFECT_TYPE_SINGLE)
  le:SetCode(EFFECT_CANNOT_CHANGE_POSITION)
  le:SetReset(RESET_EVENT|(RESETS_STANDARD&~RESET_TOFIELD))
  sc:RegisterEffect(le)
 end)
 Duel.Summon(tp,c,true,te)
end
--Search filter
function s.thfilter(c)
	return c:IsSetCard(0x24A2) and c:IsLevel(4) and c:IsAbleToHand()
end

--Search target
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil)
	end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end

--Search operation
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil)
	if #g>0 then
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		Duel.ConfirmCards(1-tp,g)
	end
end