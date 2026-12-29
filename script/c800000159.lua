--Pursuer of Justice - Myrrh the Great Dragon
local s,id=GetID()
function s.initial_effect(c)
	c:EnableReviveLimit()
	-- Native Fusion procedure: 5 distinct names
	Fusion.AddProcMixN(c,false,true,s.ffilter,5)
	--Cannot Special Summon except "Pursuer of Justice" monsters (cannot be negated)
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_CANNOT_NEGATE)
	e1:SetRange(LOCATION_MZONE)
	e1:SetTargetRange(1,0)
	e1:SetTarget(s.splimit)
	c:RegisterEffect(e1)
	--Opponent can only activate 1 Spell/Trap per turn
	Duel.AddCustomActivityCounter(id,ACTIVITY_CHAIN,function(re) return not re:IsHasType(EFFECT_TYPE_ACTIVATE) end)
 local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_CANNOT_ACTIVATE)
	e2:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e2:SetRange(LOCATION_MZONE)
	e2:SetTargetRange(0,1)
	e2:SetValue(s.actlimit)
	c:RegisterEffect(e2)
	--Banish 1 opponent's card when Fusion Summoned
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,0))
	e3:SetCategory(CATEGORY_REMOVE)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e3:SetCode(EVENT_SPSUMMON_SUCCESS)
	e3:SetProperty(EFFECT_FLAG_DELAY)
	e3:SetCountLimit(1,id)
	e3:SetCondition(s.rmcon)
	e3:SetTarget(s.rmtg)
	e3:SetOperation(s.rmop)
	c:RegisterEffect(e3)
	--Banish 5 cards from Deck and Special Summon next Standby Phase
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(id,1))
	e4:SetCategory(CATEGORY_REMOVE)
	e4:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e4:SetCode(EVENT_DESTROYED)
	e4:SetProperty(EFFECT_FLAG_DELAY)
	e4:SetCountLimit(1,{id,1})
	e4:SetCost(s.bancost)
 e4:SetTarget(s.bantg)
	e4:SetOperation(s.banop)
	c:RegisterEffect(e4)
end
s.listed_series={0x816}

--Distinct Pursuer names: use the selected group, not a hardcoded player.
function s.ffilter(c,fc,sumtype,tp,sub,mg,sg)
 return c:IsSetCard(0x816,fc,sumtype,tp) and c:IsMonsterCard()
    and (not sg or not sg:IsExists(function(tc) return tc:IsSummonCode(fc,sumtype,tp,c:GetCode(fc,sumtype,tp)) end,1,c))
end

--Cannot Special Summon except "Pursuer of Justice" monsters
function s.splimit(e,c,sump,sumtype,sumpos,targetp)
	return not c:IsSetCard(0x816)
end

--Count actual Spell/Trap card activations; never mutate state during a legality check.
function s.actlimit(e,re,tp)
 return re:IsHasType(EFFECT_TYPE_ACTIVATE) and Duel.GetCustomActivityCount(id,tp,ACTIVITY_CHAIN)>=1
end

--Banish condition: Fusion Summoned
function s.rmcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_FUSION)
end

--Mandatory, non-targeting face-down removal.
function s.rmtg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(Card.IsAbleToRemove,tp,0,LOCATION_ONFIELD,1,nil,tp,POS_FACEDOWN) end
 Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,1,1-tp,LOCATION_ONFIELD)
end
function s.rmop(e,tp)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
 local g=Duel.SelectMatchingCard(tp,Card.IsAbleToRemove,tp,0,LOCATION_ONFIELD,1,1,nil,tp,POS_FACEDOWN)
 if #g>0 then Duel.Remove(g,POS_FACEDOWN,REASON_EFFECT) end
end
function s.bancost(e,tp,eg,ep,ev,re,r,rp,chk)
 local g=Duel.GetDecktopGroup(tp,5)
 if chk==0 then return #g==5 and g:FilterCount(Card.IsAbleToRemoveAsCost,nil)==5 end
 Duel.Remove(g,POS_FACEUP,REASON_COST)
end
function s.bantg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return e:GetHandler():IsLocation(LOCATION_GRAVE|LOCATION_REMOVED) and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
end
function s.banop(e,tp)
 local c=e:GetHandler()
 if not c:IsRelateToEffect(e) then return end
 c:RegisterFlagEffect(id,RESET_EVENT|RESETS_STANDARD,0,1)
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS);e1:SetCode(EVENT_PHASE|PHASE_STANDBY)
 e1:SetCountLimit(1);e1:SetReset(RESET_PHASE|PHASE_STANDBY|RESET_SELF_TURN)
 e1:SetCondition(function(e,tp) return Duel.IsTurnPlayer(tp) end)
 e1:SetLabelObject(c)
 e1:SetOperation(function(e,tp)
  local tc=e:GetLabelObject()
  if tc:GetFlagEffect(id)>0 and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
   and tc:IsCanBeSpecialSummoned(e,0,tp,false,false) then Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP) end
 end)
 Duel.RegisterEffect(e1,tp)
end
