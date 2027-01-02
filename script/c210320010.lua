--Crystal Ruby Flash
local s,id=GetID()
function s.initial_effect(c)
    local e1=Effect.CreateEffect(c)
    e1:SetType(EFFECT_TYPE_ACTIVATE)
    e1:SetCode(EVENT_FREE_CHAIN)
    e1:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
    c:RegisterEffect(e1)
    --Banish
    local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
    e2:SetRange(LOCATION_SZONE)
    e2:SetCountLimit(1)
	e2:SetCondition(s.rmcon)
	e2:SetTarget(s.rmtg)
	e2:SetOperation(s.rmop)
	c:RegisterEffect(e2)
    --Special Summon
    local e3=Effect.CreateEffect(c)
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e3:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e3:SetType(EFFECT_TYPE_IGNITION)
    e3:SetRange(LOCATION_SZONE)
    e3:SetCountLimit(1)
	e3:SetTarget(s.sptg)
	e3:SetOperation(s.spop)
	c:RegisterEffect(e3)
end
s.listed_series={0x1034}
function s.rmcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(Card.IsSetCard,1,nil,0x1034)
end
function s.cbfilter(c)
    return c:IsFaceup() and c:IsSetCard(0x1034)
end
function s.rubyfilter(c)
	return c:IsFaceup() and c:IsCode(32710364,83575471)
end
function s.rmtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
  local n=Duel.GetMatchingGroupCount(s.cbfilter,tp,LOCATION_MZONE,0,nil)
  local d=Duel.GetFieldGroupCount(tp,0,LOCATION_DECK)>0
  local x=Duel.IsExistingMatchingCard(s.rubyfilter,tp,LOCATION_MZONE,0,1,nil) and Duel.IsExistingMatchingCard(aux.AND(Card.IsAbleToRemove,Card.IsFacedown),tp,0,LOCATION_EXTRA,1,nil)
  return n>0 and (d or x)
 end
 Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,1,1-tp,LOCATION_DECK)
end
function s.rmop(e,tp,eg,ep,ev,re,r,rp)
 local n=Duel.GetMatchingGroup(s.cbfilter,tp,LOCATION_MZONE,0,nil):GetClassCount(Card.GetCode)
 local d=math.min(n,Duel.GetFieldGroupCount(tp,0,LOCATION_DECK))
 local ex=Duel.GetMatchingGroup(aux.AND(Card.IsAbleToRemove,Card.IsFacedown),tp,0,LOCATION_EXTRA,nil)
 local x=Duel.IsExistingMatchingCard(s.rubyfilter,tp,LOCATION_MZONE,0,1,nil) and math.min(n,#ex) or 0
 if d<=0 and x<=0 then return end
 local useextra=x>0 and (d==0 or Duel.SelectYesNo(tp,aux.Stringid(id,0)))
 local limit=useextra and x or d
 local opts={}
 for i=1,limit do opts[i]=i end
 local ct=Duel.AnnounceNumber(tp,table.unpack(opts))
 if useextra then Duel.Remove(ex:RandomSelect(tp,ct),POS_FACEDOWN,REASON_EFFECT)
 else Duel.Remove(Duel.GetDecktopGroup(1-tp,ct),POS_FACEDOWN,REASON_EFFECT) end
end
function s.filter(c,e,tp)
	return (c:IsFaceup() or c:IsLocation(LOCATION_GRAVE)) and c:IsCode(32710364,83575471) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_SZONE|LOCATION_GRAVE) and chkc:IsControler(tp) and s.filter(chkc,e,tp) end
	if chk==0 then return Duel.IsExistingTarget(s.filter,tp,LOCATION_SZONE+LOCATION_GRAVE,0,1,nil,e,tp)
		and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local g=Duel.SelectTarget(tp,s.filter,tp,LOCATION_SZONE+LOCATION_GRAVE,0,1,1,nil,e,tp)
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
end
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
	end
end
