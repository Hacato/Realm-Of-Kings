--Crystal Cobalt Wing
local s,id=GetID()
function s.initial_effect(c)
    local e1=Effect.CreateEffect(c)
    e1:SetType(EFFECT_TYPE_ACTIVATE)
    e1:SetCode(EVENT_FREE_CHAIN)
    e1:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
    c:RegisterEffect(e1)
    --Excavate
    local e2=Effect.CreateEffect(c)
    e2:SetType(EFFECT_TYPE_IGNITION)
    e2:SetRange(LOCATION_SZONE)
    e2:SetTarget(s.target)
    e2:SetOperation(s.operation)
    c:RegisterEffect(e2)
 local patch=Effect.CreateEffect(c)
 patch:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
 patch:SetCode(EVENT_ADJUST)
 patch:SetRange(LOCATION_SZONE)
 patch:SetOperation(s.patcheagle)
 c:RegisterEffect(patch)
end
s.listed_series={0x1034}
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
    local tc=Duel.GetDecktopGroup(tp,1):GetFirst()
	if chk==0 then return tc and Duel.GetFieldGroupCount(tp,LOCATION_DECK,0)>0 end
end
function s.operation(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not Duel.IsPlayerCanDiscardDeck(tp,1) then return end
	Duel.ConfirmDecktop(tp,1)
	local tc=Duel.GetDecktopGroup(tp,1):GetFirst()
	if tc:IsSetCard(SET_CRYSTAL_BEAST) and tc:IsMonster() then
  if Duel.SendtoHand(tc,tp,REASON_EFFECT)<=0 then return end 
        if Duel.GetFlagEffect(tp,id+tc:GetCode())==0 and tc:IsCanBeSpecialSummoned(e,0,tp,false,false) and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.SelectYesNo(tp,aux.Stringid(id,0)) then
            Duel.DisableShuffleCheck()
            Duel.BreakEffect()
            if Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)>0 then
   Duel.RegisterFlagEffect(tp,id+tc:GetCode(),RESET_PHASE|PHASE_END,0,1)
  end
        end
    else
        Duel.SendtoGrave(tc,REASON_EFFECT)
        --Negate its effects until the end of the turn
        local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_DISABLE)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		c:RegisterEffect(e1)
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_SINGLE)
		e2:SetCode(EFFECT_DISABLE_EFFECT)
		e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e2:SetValue(RESET_TURN_SET)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		c:RegisterEffect(e2)
    end
end

-- Adapt the real stock effect: same CountLimit and natural stock targeting
-- if Wing is absent, disabled, or controlled by the other player.
s.eagle_patched={}
function s.wingactive(tp)
 return Duel.IsExistingMatchingCard(function(c) return c:IsFaceup() and c:IsCode(id) and not c:IsDisabled() end,tp,LOCATION_SZONE,0,1,nil)
end
function s.patcheagle(e,tp)
 local g=Duel.GetMatchingGroup(aux.FaceupFilter(Card.IsCode,21698716,45236142),tp,LOCATION_MZONE,LOCATION_MZONE,nil)
 for ec in aux.Next(g) do
  local code=ec:GetOriginalCode()
  for _,ef in ipairs({ec:GetOwnEffects()}) do
   if not s.eagle_patched[ef] and ef:GetDescription()==aux.Stringid(code,1) and ef:IsHasType(EFFECT_TYPE_IGNITION) then
    s.eagle_patched[ef]=true
    local oldtg=ef:GetTarget()
    local oldop=ef:GetOperation()
    local advanced=code==45236142
    local function candidate(c)
     local ok=c:IsLocation(LOCATION_ONFIELD) and c:IsFaceup() and c:IsSetCard(advanced and SET_ADVANCED_CRYSTAL_BEAST or SET_CRYSTAL_BEAST)
     if not ok then ok=c:IsLocation(LOCATION_GRAVE|LOCATION_REMOVED) and (not c:IsLocation(LOCATION_REMOVED) or c:IsFaceup()) and c:IsMonster() and c:IsSetCard(SET_CRYSTAL_BEAST) end
     return ok and (c:IsAbleToDeck() or advanced and c:IsAbleToHand())
    end
    ef:SetTarget(function(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
     if not s.wingactive(tp) then return oldtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc) end
     if chkc then return chkc:IsControler(tp) and candidate(chkc) end
     local loc=LOCATION_ONFIELD|LOCATION_GRAVE|LOCATION_REMOVED
     if chk==0 then return Duel.IsExistingTarget(candidate,tp,loc,0,1,nil) end
     Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)
     local sg=Duel.SelectTarget(tp,candidate,tp,loc,0,1,1,nil)
     Duel.SetPossibleOperationInfo(0,CATEGORY_TODECK,sg,1,tp,loc)
     if advanced then Duel.SetPossibleOperationInfo(0,CATEGORY_TOHAND,sg,1,tp,loc) end
    end)
    ef:SetOperation(function(e,tp,eg,ep,ev,re,r,rp)
     local tc=Duel.GetFirstTarget()
     -- Once legally targeted while Wing applied, normal chain resolution continues.
     if tc and tc:IsRelateToEffect(e) and not tc:IsLocation(LOCATION_ONFIELD) then
      if advanced then
       aux.ToHandOrElse(tc,tp,Card.IsAbleToDeck,function(x) Duel.SendtoDeck(x,nil,SEQ_DECKTOP,REASON_EFFECT) end,aux.Stringid(45236142,2))
      else Duel.SendtoDeck(tc,nil,SEQ_DECKTOP,REASON_EFFECT) end
     else return oldop(e,tp,eg,ep,ev,re,r,rp) end
    end)
   end
  end
 end
end
