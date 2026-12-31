--FURY - Fusion of Happiness
local s,id=GetID()
function s.initial_effect(c)
	--Activate
	local e1=Fusion.CreateSummonEff(c,aux.FilterBoolFunction(Card.IsSetCard,0x716),s.matfilter,s.fextra)
	e1:SetCountLimit(1,id)
	c:RegisterEffect(e1)
	--Destroy replace
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e2:SetCode(EFFECT_DESTROY_REPLACE)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetTarget(s.reptg)
	e2:SetValue(s.repval)
	e2:SetOperation(s.repop)
	c:RegisterEffect(e2)
end
function s.matfilter(c,e,tp)
 return c:IsMonster() and c:IsLocation(LOCATION_HAND|LOCATION_MZONE) and c:IsControler(tp) and c:IsAbleToGrave()
end
function s.fextra(e,tp,mg)
	return Duel.GetMatchingGroup(Fusion.IsMonsterFilter(function(c) return c:IsFaceup() and c:IsAbleToGrave() end),tp,0,LOCATION_MZONE,nil)
end
function s.repfilter(c,tp)
	return c:IsControler(tp) and c:IsLocation(LOCATION_SZONE) and c:GetSequence()<5
		and not c:IsReason(REASON_REPLACE) and c:IsReason(REASON_EFFECT) and c:GetReasonPlayer()==1-tp
end
function s.reptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsAbleToRemove() and eg:IsExists(s.repfilter,1,nil,tp) end
	if not Duel.SelectEffectYesNo(tp,e:GetHandler(),96) then return false end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESREPLACE)
 local g=eg:FilterSelect(tp,s.repfilter,1,1,nil,tp)
 e:SetLabelObject(g:GetFirst())
 return true
end
function s.repval(e,c)
	return c==e:GetLabelObject()
end
function s.repop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Remove(e:GetHandler(),POS_FACEUP,REASON_EFFECT)
end